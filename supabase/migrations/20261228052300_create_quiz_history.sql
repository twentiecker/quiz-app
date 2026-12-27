CREATE TABLE public.quiz_history (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
    package_name text NOT NULL,
    correct_count integer NOT NULL CHECK (correct_count BETWEEN 0 AND 10),
    total_questions integer NOT NULL CHECK (total_questions = 10),
    score integer NOT NULL CHECK (score BETWEEN 0 AND 100),
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.quiz_history_answers (
    history_id uuid NOT NULL
        REFERENCES public.quiz_history (id) ON DELETE CASCADE,
    question_number smallint NOT NULL CHECK (question_number BETWEEN 1 AND 10),
    question_text text NOT NULL,
    user_answer text NOT NULL,
    correct_answer text NOT NULL,
    explanation text NOT NULL,
    is_correct boolean NOT NULL,
    PRIMARY KEY (history_id, question_number)
);

ALTER TABLE public.quiz_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_history_answers ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE
    public.quiz_history,
    public.quiz_history_answers
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON TABLE
    public.quiz_history,
    public.quiz_history_answers
TO authenticated;

CREATE POLICY quiz_history_owner_select
    ON public.quiz_history
    FOR SELECT
    TO authenticated
    USING ((SELECT auth.uid()) = user_id);

CREATE POLICY quiz_history_answers_owner_select
    ON public.quiz_history_answers
    FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1
            FROM public.quiz_history AS history
            WHERE history.id = quiz_history_answers.history_id
              AND history.user_id = (SELECT auth.uid())
        )
    );

CREATE OR REPLACE FUNCTION public.grade_quiz_session(p_answers jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $function$
DECLARE
    v_question_count integer;
    v_package_count integer;
    v_correct_count bigint;
    v_results jsonb;
    v_user_id uuid;
    v_history_id uuid;
    v_package_name text;
    v_score integer;
BEGIN
    IF jsonb_typeof(p_answers) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION 'Answers must be a JSON array';
    END IF;

    IF jsonb_array_length(p_answers) <> 10 THEN
        RAISE EXCEPTION 'A quiz session must contain exactly 10 answers';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM jsonb_array_elements(p_answers) AS answer(value)
        WHERE jsonb_typeof(answer.value) IS DISTINCT FROM 'object'
           OR jsonb_typeof(answer.value -> 'question_id') IS DISTINCT FROM 'string'
           OR jsonb_typeof(answer.value -> 'option_id') IS DISTINCT FROM 'string'
              AND jsonb_typeof(answer.value -> 'option_id') IS DISTINCT FROM 'null'
           OR (answer.value ->> 'question_id')
              !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
           OR (
                answer.value ->> 'option_id' IS NOT NULL
                AND (answer.value ->> 'option_id')
                    !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
           )
    ) THEN
        RAISE EXCEPTION 'Each answer must have a valid question_id and a UUID or null option_id';
    END IF;

    IF (
        SELECT count(DISTINCT (answer.value ->> 'question_id')::uuid)
        FROM jsonb_array_elements(p_answers) AS answer(value)
    ) <> 10 THEN
        RAISE EXCEPTION 'Answers must contain 10 different questions';
    END IF;

    SELECT count(*), count(DISTINCT question.package_id)
    INTO v_question_count, v_package_count
    FROM jsonb_array_elements(p_answers) AS answer(value)
    JOIN public.questions AS question
      ON question.id = (answer.value ->> 'question_id')::uuid;

    IF v_question_count <> 10 OR v_package_count <> 1 THEN
        RAISE EXCEPTION 'All 10 questions must belong to one package';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM jsonb_array_elements(p_answers) AS answer(value)
        WHERE answer.value ->> 'option_id' IS NOT NULL
          AND NOT EXISTS (
              SELECT 1
              FROM public.options AS option_row
              WHERE option_row.id = (answer.value ->> 'option_id')::uuid
                AND option_row.question_id = (answer.value ->> 'question_id')::uuid
          )
    ) THEN
        RAISE EXCEPTION 'Each selected option must belong to its question';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM jsonb_array_elements(p_answers) AS answer(value)
        JOIN public.questions AS question
          ON question.id = (answer.value ->> 'question_id')::uuid
        LEFT JOIN public.answer_keys AS answer_key
          ON answer_key.question_id = question.id
        WHERE answer_key.question_id IS NULL
    ) THEN
        RAISE EXCEPTION 'A question in this session has no answer key';
    END IF;

    SELECT
        count(*) FILTER (
            WHERE (answer.value ->> 'option_id')::uuid = answer_key.correct_option_id
        ),
        jsonb_agg(
            jsonb_build_object(
                'question_id', question.id,
                'is_correct', coalesce(
                    (answer.value ->> 'option_id')::uuid = answer_key.correct_option_id,
                    false
                ),
                'correct_option_id', answer_key.correct_option_id,
                'explanation', answer_key.explanation
            )
            ORDER BY answer.ordinality
        )
    INTO v_correct_count, v_results
    FROM jsonb_array_elements(p_answers) WITH ORDINALITY AS answer(value, ordinality)
    JOIN public.questions AS question
      ON question.id = (answer.value ->> 'question_id')::uuid
    JOIN public.answer_keys AS answer_key
      ON answer_key.question_id = question.id;

    v_score := round(v_correct_count * 100.0 / 10)::integer;
    v_user_id := auth.uid();

    IF v_user_id IS NOT NULL THEN
        SELECT package.name
        INTO v_package_name
        FROM jsonb_array_elements(p_answers) AS answer(value)
        JOIN public.questions AS question
          ON question.id = (answer.value ->> 'question_id')::uuid
        JOIN public.packages AS package
          ON package.id = question.package_id
        LIMIT 1;

        INSERT INTO public.quiz_history (
            user_id,
            package_name,
            correct_count,
            total_questions,
            score
        )
        VALUES (
            v_user_id,
            v_package_name,
            v_correct_count,
            10,
            v_score
        )
        RETURNING id INTO v_history_id;

        INSERT INTO public.quiz_history_answers (
            history_id,
            question_number,
            question_text,
            user_answer,
            correct_answer,
            explanation,
            is_correct
        )
        SELECT
            v_history_id,
            answer.ordinality,
            question.question_text,
            coalesce(user_option.option_text, 'Tidak dijawab'),
            correct_option.option_text,
            answer_key.explanation,
            coalesce(user_option.id = answer_key.correct_option_id, false)
        FROM jsonb_array_elements(p_answers) WITH ORDINALITY AS answer(value, ordinality)
        JOIN public.questions AS question
          ON question.id = (answer.value ->> 'question_id')::uuid
        JOIN public.answer_keys AS answer_key
          ON answer_key.question_id = question.id
        JOIN public.options AS correct_option
          ON correct_option.id = answer_key.correct_option_id
        LEFT JOIN public.options AS user_option
          ON user_option.id = (answer.value ->> 'option_id')::uuid
         AND user_option.question_id = question.id;
    END IF;

    RETURN jsonb_build_object(
        'correct_count', v_correct_count,
        'total_questions', 10,
        'score', v_score,
        'results', v_results
    );
END;
$function$;

REVOKE ALL PRIVILEGES ON FUNCTION public.grade_quiz_session(jsonb)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.grade_quiz_session(jsonb)
TO anon, authenticated;

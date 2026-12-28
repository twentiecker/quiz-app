ALTER TABLE public.quiz_history
    ADD COLUMN package_id uuid;

CREATE TABLE public.quiz_sessions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    package_id uuid NOT NULL,
    package_name text NOT NULL,
    subject_id uuid NOT NULL,
    user_id uuid REFERENCES auth.users (id) ON DELETE CASCADE,
    created_at timestamptz NOT NULL DEFAULT now(),
    graded_at timestamptz,
    submitted_answers jsonb,
    result jsonb,
    CONSTRAINT quiz_sessions_grading_state
        CHECK (
            (graded_at IS NULL AND submitted_answers IS NULL AND result IS NULL)
            OR (graded_at IS NOT NULL AND submitted_answers IS NOT NULL AND result IS NOT NULL)
        )
);

CREATE TABLE public.quiz_session_questions (
    session_id uuid NOT NULL
        REFERENCES public.quiz_sessions (id) ON DELETE CASCADE,
    question_number smallint NOT NULL CHECK (question_number BETWEEN 1 AND 10),
    question_id uuid NOT NULL,
    question_text text NOT NULL,
    options jsonb NOT NULL,
    correct_option_id uuid NOT NULL,
    explanation text NOT NULL,
    PRIMARY KEY (session_id, question_number),
    UNIQUE (session_id, question_id)
);

ALTER TABLE public.quiz_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_session_questions ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE
    public.quiz_sessions,
    public.quiz_session_questions
FROM PUBLIC, anon, authenticated;

DROP FUNCTION IF EXISTS public.grade_quiz_session(jsonb);

CREATE FUNCTION public.start_quiz_session(p_package_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $function$
DECLARE
    v_package_name text;
    v_subject_id uuid;
    v_question_count integer;
    v_eligible_count integer;
    v_session_id uuid;
    v_questions jsonb;
BEGIN
    SELECT package.name, package.subject_id
    INTO v_package_name, v_subject_id
    FROM public.packages AS package
    WHERE package.id = p_package_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Quiz package was not found';
    END IF;

    SELECT count(*)
    INTO v_question_count
    FROM public.questions AS question
    WHERE question.package_id = p_package_id;

    IF v_question_count < 10 THEN
        RETURN jsonb_build_object(
            'package', jsonb_build_object(
                'id', p_package_id,
                'name', v_package_name,
                'subject_id', v_subject_id
            ),
            'question_count', v_question_count,
            'questions', '[]'::jsonb
        );
    END IF;

    SELECT count(*)
    INTO v_eligible_count
    FROM public.questions AS question
    JOIN public.answer_keys AS answer_key
      ON answer_key.question_id = question.id
    WHERE question.package_id = p_package_id
      AND (
          SELECT count(*)
          FROM public.options AS option_row
          WHERE option_row.question_id = question.id
      ) = 4;

    IF v_eligible_count < 10 THEN
        RAISE EXCEPTION 'Quiz package must have at least 10 complete questions';
    END IF;

    v_session_id := gen_random_uuid();

    INSERT INTO public.quiz_sessions (
        id,
        package_id,
        package_name,
        subject_id,
        user_id
    )
    VALUES (
        v_session_id,
        p_package_id,
        v_package_name,
        v_subject_id,
        auth.uid()
    );

    WITH selected_questions AS (
        SELECT
            question.id,
            question.question_text,
            answer_key.correct_option_id,
            answer_key.explanation
        FROM public.questions AS question
        JOIN public.answer_keys AS answer_key
          ON answer_key.question_id = question.id
        WHERE question.package_id = p_package_id
          AND (
              SELECT count(*)
              FROM public.options AS option_row
              WHERE option_row.question_id = question.id
          ) = 4
        ORDER BY random()
        LIMIT 10
    ),
    numbered_questions AS (
        SELECT
            row_number() OVER (ORDER BY random())::smallint AS question_number,
            selected_questions.*
        FROM selected_questions
    )
    INSERT INTO public.quiz_session_questions (
        session_id,
        question_number,
        question_id,
        question_text,
        options,
        correct_option_id,
        explanation
    )
    SELECT
        v_session_id,
        numbered_questions.question_number,
        numbered_questions.id,
        numbered_questions.question_text,
        (
            SELECT jsonb_agg(
                jsonb_build_object(
                    'id', option_row.id,
                    'option_text', option_row.option_text
                )
                ORDER BY random()
            )
            FROM public.options AS option_row
            WHERE option_row.question_id = numbered_questions.id
        ),
        numbered_questions.correct_option_id,
        numbered_questions.explanation
    FROM numbered_questions;

    SELECT jsonb_agg(
        jsonb_build_object(
            'id', question.question_id,
            'question_text', question.question_text,
            'options', question.options
        )
        ORDER BY question.question_number
    )
    INTO v_questions
    FROM public.quiz_session_questions AS question
    WHERE question.session_id = v_session_id;

    RETURN jsonb_build_object(
        'session_id', v_session_id,
        'package', jsonb_build_object(
            'id', p_package_id,
            'name', v_package_name,
            'subject_id', v_subject_id
        ),
        'question_count', v_question_count,
        'questions', v_questions
    );
END;
$function$;

CREATE FUNCTION public.grade_quiz_session(p_session_id uuid, p_answers jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $function$
DECLARE
    v_session public.quiz_sessions%ROWTYPE;
    v_answer_count integer;
    v_correct_count integer;
    v_submitted_answers jsonb;
    v_results jsonb;
    v_result jsonb;
    v_history_id uuid;
BEGIN
    SELECT session.*
    INTO v_session
    FROM public.quiz_sessions AS session
    WHERE session.id = p_session_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Quiz session was not found';
    END IF;

    IF v_session.user_id IS NOT NULL
       AND v_session.user_id IS DISTINCT FROM auth.uid() THEN
        RAISE EXCEPTION 'Quiz session does not belong to the current user';
    END IF;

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
           OR (answer.value ->> 'question_id')
              !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
           OR (answer.value ->> 'option_id')
              !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    ) THEN
        RAISE EXCEPTION 'Each answer must have a valid question_id and option_id';
    END IF;

    SELECT count(DISTINCT (answer.value ->> 'question_id')::uuid)
    INTO v_answer_count
    FROM jsonb_array_elements(p_answers) AS answer(value);

    IF v_answer_count <> 10 THEN
        RAISE EXCEPTION 'Answers must contain 10 different questions';
    END IF;

    IF (
        SELECT count(*)
        FROM public.quiz_session_questions AS question
        WHERE question.session_id = p_session_id
    ) <> 10 THEN
        RAISE EXCEPTION 'Quiz session does not contain exactly 10 questions';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM jsonb_array_elements(p_answers) AS answer(value)
        WHERE NOT EXISTS (
            SELECT 1
            FROM public.quiz_session_questions AS question
            WHERE question.session_id = p_session_id
              AND question.question_id = (answer.value ->> 'question_id')::uuid
              AND EXISTS (
                  SELECT 1
                  FROM jsonb_array_elements(question.options) AS option_row(value)
                  WHERE option_row.value ->> 'id' = answer.value ->> 'option_id'
              )
        )
    ) THEN
        RAISE EXCEPTION 'Each answer must belong to a question and option in this session';
    END IF;

    SELECT jsonb_agg(
        jsonb_build_object(
            'question_id', question.question_id,
            'option_id', answer.value ->> 'option_id'
        )
        ORDER BY question.question_number
    )
    INTO v_submitted_answers
    FROM public.quiz_session_questions AS question
    JOIN jsonb_array_elements(p_answers) AS answer(value)
      ON question.question_id = (answer.value ->> 'question_id')::uuid
    WHERE question.session_id = p_session_id;

    IF v_session.graded_at IS NOT NULL THEN
        IF v_session.submitted_answers = v_submitted_answers THEN
            RETURN v_session.result;
        END IF;

        RAISE EXCEPTION 'Quiz session has already been graded';
    END IF;

    SELECT
        count(*) FILTER (
            WHERE (answer.value ->> 'option_id')::uuid = question.correct_option_id
        ),
        jsonb_agg(
            jsonb_build_object(
                'question_id', question.question_id,
                'is_correct', (answer.value ->> 'option_id')::uuid = question.correct_option_id,
                'correct_option_id', question.correct_option_id,
                'explanation', question.explanation
            )
            ORDER BY answer.ordinality
        )
    INTO v_correct_count, v_results
    FROM jsonb_array_elements(p_answers) WITH ORDINALITY AS answer(value, ordinality)
    JOIN public.quiz_session_questions AS question
      ON question.session_id = p_session_id
     AND question.question_id = (answer.value ->> 'question_id')::uuid;

    v_result := jsonb_build_object(
        'correct_count', v_correct_count,
        'total_questions', 10,
        'score', round(v_correct_count * 100.0 / 10)::integer,
        'results', v_results
    );

    IF v_session.user_id IS NOT NULL
       AND v_session.user_id = auth.uid() THEN
        INSERT INTO public.quiz_history (
            user_id,
            package_id,
            package_name,
            correct_count,
            total_questions,
            score
        )
        VALUES (
            v_session.user_id,
            v_session.package_id,
            v_session.package_name,
            v_correct_count,
            10,
            round(v_correct_count * 100.0 / 10)::integer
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
            question.question_number,
            question.question_text,
            selected_option.value ->> 'option_text',
            correct_option.value ->> 'option_text',
            question.explanation,
            selected_option.value ->> 'id' = question.correct_option_id::text
        FROM public.quiz_session_questions AS question
        JOIN jsonb_array_elements(v_submitted_answers) AS answer(value)
          ON question.question_id = (answer.value ->> 'question_id')::uuid
        CROSS JOIN LATERAL jsonb_array_elements(question.options) AS selected_option(value)
        CROSS JOIN LATERAL jsonb_array_elements(question.options) AS correct_option(value)
        WHERE question.session_id = p_session_id
          AND selected_option.value ->> 'id' = answer.value ->> 'option_id'
          AND correct_option.value ->> 'id' = question.correct_option_id::text;
    END IF;

    UPDATE public.quiz_sessions AS session
    SET
        graded_at = now(),
        submitted_answers = v_submitted_answers,
        result = v_result
    WHERE session.id = p_session_id;

    RETURN v_result;
END;
$function$;

REVOKE ALL PRIVILEGES ON FUNCTION public.start_quiz_session(uuid)
FROM PUBLIC, anon, authenticated;

REVOKE ALL PRIVILEGES ON FUNCTION public.grade_quiz_session(uuid, jsonb)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.start_quiz_session(uuid)
TO anon, authenticated;

GRANT EXECUTE ON FUNCTION public.grade_quiz_session(uuid, jsonb)
TO anon, authenticated;

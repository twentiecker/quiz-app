CREATE TABLE public.subjects (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name text NOT NULL UNIQUE,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.packages (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    subject_id uuid NOT NULL REFERENCES public.subjects (id) ON DELETE CASCADE,
    name text NOT NULL,
    grade_level text,
    description text,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (subject_id, name)
);

CREATE TABLE public.questions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    package_id uuid NOT NULL REFERENCES public.packages (id) ON DELETE CASCADE,
    question_text text NOT NULL,
    sort_order smallint NOT NULL CHECK (sort_order > 0),
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (package_id, sort_order)
);

CREATE TABLE public.options (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    question_id uuid NOT NULL REFERENCES public.questions (id) ON DELETE CASCADE,
    option_text text NOT NULL,
    sort_order smallint NOT NULL CHECK (sort_order BETWEEN 1 AND 4),
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (question_id, sort_order),
    UNIQUE (question_id, id)
);

CREATE TABLE public.answer_keys (
    question_id uuid PRIMARY KEY REFERENCES public.questions (id) ON DELETE CASCADE,
    correct_option_id uuid NOT NULL,
    explanation text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT answer_keys_option_belongs_to_question
        FOREIGN KEY (question_id, correct_option_id)
        REFERENCES public.options (question_id, id)
        ON DELETE CASCADE
);

ALTER TABLE public.subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.packages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.options ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.answer_keys ENABLE ROW LEVEL SECURITY;

CREATE POLICY subjects_public_read
    ON public.subjects
    FOR SELECT
    TO anon, authenticated
    USING (true);

CREATE POLICY packages_public_read
    ON public.packages
    FOR SELECT
    TO anon, authenticated
    USING (true);

CREATE POLICY questions_public_read
    ON public.questions
    FOR SELECT
    TO anon, authenticated
    USING (true);

CREATE POLICY options_public_read
    ON public.options
    FOR SELECT
    TO anon, authenticated
    USING (true);

REVOKE ALL PRIVILEGES ON TABLE
    public.subjects,
    public.packages,
    public.questions,
    public.options,
    public.answer_keys
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON TABLE
    public.subjects,
    public.packages,
    public.questions,
    public.options
TO anon, authenticated;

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

    RETURN jsonb_build_object(
        'correct_count', v_correct_count,
        'total_questions', 10,
        'score', round(v_correct_count * 100.0 / 10)::integer,
        'results', v_results
    );
END;
$function$;

REVOKE ALL PRIVILEGES ON FUNCTION public.grade_quiz_session(jsonb)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.grade_quiz_session(jsonb)
TO anon, authenticated;

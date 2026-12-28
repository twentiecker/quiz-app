ALTER TABLE public.profiles
    ADD COLUMN leaderboard_opt_in boolean NOT NULL DEFAULT false;

REVOKE UPDATE (leaderboard_opt_in) ON TABLE public.profiles
FROM PUBLIC, anon, authenticated;

GRANT UPDATE (leaderboard_opt_in) ON TABLE public.profiles
TO authenticated;

CREATE FUNCTION public.get_leaderboard(
    p_subject_id uuid,
    p_class_id uuid
)
RETURNS TABLE (
    rank bigint,
    nickname text,
    avatar text,
    class_label text,
    points bigint,
    is_me boolean
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $function$
BEGIN
    IF auth.uid() IS NULL THEN
        RAISE EXCEPTION 'Login is required to view the leaderboard';
    END IF;

    IF p_subject_id IS NULL THEN
        RAISE EXCEPTION 'A subject must be selected';
    END IF;

    RETURN QUERY
    WITH eligible_history AS (
        SELECT
            history.user_id,
            history.package_id,
            history.score,
            history.created_at
        FROM public.quiz_history AS history
        JOIN public.packages AS package
          ON package.id = history.package_id
        JOIN public.profiles AS participant
          ON participant.id = history.user_id
         AND participant.leaderboard_opt_in IS TRUE
        WHERE history.package_id IS NOT NULL
          AND package.subject_id = p_subject_id
          AND (p_class_id IS NULL OR package.class_id = p_class_id)
    ),
    best_package_scores AS (
        SELECT
            ranked_package_scores.user_id,
            ranked_package_scores.package_id,
            ranked_package_scores.score,
            ranked_package_scores.created_at
        FROM (
            SELECT
                eligible_history.*,
                row_number() OVER (
                    PARTITION BY eligible_history.user_id, eligible_history.package_id
                    ORDER BY eligible_history.score DESC, eligible_history.created_at ASC
                ) AS score_position
            FROM eligible_history
        ) AS ranked_package_scores
        WHERE ranked_package_scores.score_position = 1
    ),
    user_totals AS (
        SELECT
            best_package_scores.user_id,
            sum(best_package_scores.score)::bigint AS points,
            max(best_package_scores.created_at) AS reached_at
        FROM best_package_scores
        GROUP BY best_package_scores.user_id
    ),
    ranked_users AS (
        SELECT
            row_number() OVER (
                ORDER BY user_totals.points DESC, user_totals.reached_at ASC, user_totals.user_id ASC
            ) AS ranking_position,
            participant.nickname,
            participant.avatar,
            class.label AS class_label,
            user_totals.points,
            user_totals.user_id = auth.uid() AS is_me
        FROM user_totals
        JOIN public.profiles AS participant
          ON participant.id = user_totals.user_id
         AND participant.leaderboard_opt_in IS TRUE
        LEFT JOIN public.classes AS class
          ON class.id = participant.class_id
    )
    SELECT
        ranked_users.ranking_position,
        ranked_users.nickname,
        ranked_users.avatar,
        ranked_users.class_label,
        ranked_users.points,
        ranked_users.is_me
    FROM ranked_users
    WHERE ranked_users.ranking_position <= 10
       OR (ranked_users.is_me AND ranked_users.ranking_position > 10)
    ORDER BY
        CASE
            WHEN ranked_users.is_me AND ranked_users.ranking_position > 10 THEN 1
            ELSE 0
        END,
        ranked_users.ranking_position;
END;
$function$;

REVOKE ALL PRIVILEGES ON FUNCTION public.get_leaderboard(uuid, uuid)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.get_leaderboard(uuid, uuid)
TO authenticated;

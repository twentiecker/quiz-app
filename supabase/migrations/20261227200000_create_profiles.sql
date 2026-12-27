CREATE TABLE public.profiles (
    id uuid PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
    nickname text NOT NULL DEFAULT 'Teman'
        CONSTRAINT profiles_nickname_length CHECK (char_length(nickname) BETWEEN 1 AND 20),
    avatar text NOT NULL DEFAULT '🐼'
        CONSTRAINT profiles_avatar_allowed CHECK (
            avatar IN ('🐼', '🦊', '🐸', '🐱', '🐰', '🐻', '🦄', '🐯', '🐨', '🐙')
        ),
    kelas text
        CONSTRAINT profiles_kelas_length CHECK (
            kelas IS NULL OR char_length(kelas) <= 20
        ),
    created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.profiles FROM PUBLIC, anon, authenticated;
GRANT SELECT ON TABLE public.profiles TO authenticated;
GRANT UPDATE (nickname, avatar, kelas) ON TABLE public.profiles TO authenticated;

CREATE POLICY profiles_owner_select
    ON public.profiles
    FOR SELECT
    TO authenticated
    USING ((SELECT auth.uid()) = id);

CREATE POLICY profiles_owner_update
    ON public.profiles
    FOR UPDATE
    TO authenticated
    USING ((SELECT auth.uid()) = id)
    WITH CHECK ((SELECT auth.uid()) = id);

CREATE FUNCTION public.create_profile_for_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $function$
DECLARE
    v_nickname text;
    v_avatar text;
BEGIN
    v_nickname := left(
        coalesce(nullif(btrim(NEW.raw_user_meta_data ->> 'nickname'), ''), 'Teman'),
        20
    );
    v_avatar := coalesce(NEW.raw_user_meta_data ->> 'avatar', '🐼');

    IF v_avatar NOT IN ('🐼', '🦊', '🐸', '🐱', '🐰', '🐻', '🦄', '🐯', '🐨', '🐙') THEN
        v_avatar := '🐼';
    END IF;

    INSERT INTO public.profiles (id, nickname, avatar)
    VALUES (NEW.id, v_nickname, v_avatar)
    ON CONFLICT (id) DO NOTHING;

    RETURN NEW;
END;
$function$;

REVOKE ALL PRIVILEGES ON FUNCTION public.create_profile_for_new_user()
FROM PUBLIC, anon, authenticated;

CREATE TRIGGER on_auth_user_created_create_profile
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.create_profile_for_new_user();

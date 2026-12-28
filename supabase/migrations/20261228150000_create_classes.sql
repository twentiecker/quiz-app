CREATE TABLE public.classes (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    label text NOT NULL UNIQUE,
    sort_order integer NOT NULL UNIQUE CHECK (sort_order > 0)
);

INSERT INTO public.classes (id, label, sort_order)
VALUES
    ('71000000-0000-4000-8000-000000000001', 'Kelas 1', 1),
    ('71000000-0000-4000-8000-000000000002', 'Kelas 2', 2),
    ('71000000-0000-4000-8000-000000000003', 'Kelas 3', 3),
    ('71000000-0000-4000-8000-000000000004', 'Kelas 4', 4),
    ('71000000-0000-4000-8000-000000000005', 'Kelas 5', 5),
    ('71000000-0000-4000-8000-000000000006', 'Kelas 6', 6),
    ('71000000-0000-4000-8000-000000000007', 'Kelas 7', 7),
    ('71000000-0000-4000-8000-000000000008', 'Kelas 8', 8),
    ('71000000-0000-4000-8000-000000000009', 'Kelas 9', 9),
    ('71000000-0000-4000-8000-000000000010', 'Kelas 10', 10),
    ('71000000-0000-4000-8000-000000000011', 'Kelas 11', 11),
    ('71000000-0000-4000-8000-000000000012', 'Kelas 12', 12),
    ('71000000-0000-4000-8000-000000000013', 'Umum', 13),
    ('71000000-0000-4000-8000-000000000014', 'Kelas S1', 14),
    ('71000000-0000-4000-8000-000000000015', 'Kelas S2', 15),
    ('71000000-0000-4000-8000-000000000016', 'Kelas S3', 16),
    ('71000000-0000-4000-8000-000000000017', 'Kelas Magang', 17),
    ('71000000-0000-4000-8000-000000000018', 'Kelas Karyawan', 18),
    ('71000000-0000-4000-8000-000000000019', 'Kelas Profesi', 19);

ALTER TABLE public.packages
    ADD COLUMN class_id uuid;

ALTER TABLE public.profiles
    ADD COLUMN class_id uuid;

DO $migration$
DECLARE
    v_unmapped_packages text;
BEGIN
    SELECT string_agg(
        format('%I (grade_level=%s)', package.name, quote_nullable(package.grade_level)),
        ', '
        ORDER BY package.name
    )
    INTO v_unmapped_packages
    FROM public.packages AS package
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.classes AS class
        WHERE lower(btrim(package.grade_level)) = lower(class.label)
           OR lower(btrim(package.grade_level)) = lower(regexp_replace(class.label, '^Kelas ', ''))
    );

    IF v_unmapped_packages IS NOT NULL THEN
        RAISE EXCEPTION
            'Cannot migrate package class: grade_level is empty or unknown for package(s): %',
            v_unmapped_packages;
    END IF;
END;
$migration$;

UPDATE public.packages AS package
SET class_id = class.id
FROM public.classes AS class
WHERE lower(btrim(package.grade_level)) = lower(class.label)
   OR lower(btrim(package.grade_level)) = lower(regexp_replace(class.label, '^Kelas ', ''));

UPDATE public.profiles AS profile
SET class_id = class.id
FROM public.classes AS class
WHERE profile.kelas IS NOT NULL
  AND btrim(profile.kelas) <> ''
  AND (
      lower(btrim(profile.kelas)) = lower(class.label)
      OR lower(btrim(profile.kelas)) = lower(regexp_replace(class.label, '^Kelas ', ''))
  );

ALTER TABLE public.packages
    ALTER COLUMN class_id SET NOT NULL,
    ADD CONSTRAINT packages_class_id_fkey
        FOREIGN KEY (class_id)
        REFERENCES public.classes (id)
        ON DELETE RESTRICT;

ALTER TABLE public.profiles
    ADD CONSTRAINT profiles_class_id_fkey
        FOREIGN KEY (class_id)
        REFERENCES public.classes (id)
        ON DELETE SET NULL;

ALTER TABLE public.classes ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.classes
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON TABLE public.classes
TO anon, authenticated;

CREATE POLICY classes_public_select
    ON public.classes
    FOR SELECT
    TO anon, authenticated
    USING (true);

GRANT UPDATE (class_id) ON TABLE public.profiles
TO authenticated;

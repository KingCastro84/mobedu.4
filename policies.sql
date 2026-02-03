-- 1. Create Storage Bucket (Fixes file uploads/downloads)
INSERT INTO storage.buckets (id, name, public) 
VALUES ('exam-papers', 'exam-papers', true)
ON CONFLICT (id) DO NOTHING;

-- 2. Enable RLS on all tables
ALTER TABLE schools ENABLE ROW LEVEL SECURITY;
ALTER TABLE students ENABLE ROW LEVEL SECURITY;
ALTER TABLE exams ENABLE ROW LEVEL SECURITY;
ALTER TABLE results ENABLE ROW LEVEL SECURITY;
ALTER TABLE records ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE student_reports ENABLE ROW LEVEL SECURITY;

-- 3. Essential Policies (The Fix) - DROP FIRST TO AVOID DUPLICATE ERRORS
DROP POLICY IF EXISTS "Public Read Schools" ON schools;
CREATE POLICY "Public Read Schools" ON schools FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public Read Exams" ON exams;
CREATE POLICY "Public Read Exams" ON exams FOR SELECT USING (true);

DROP POLICY IF EXISTS "Users view own profile" ON profiles;
CREATE POLICY "Users view own profile" ON profiles FOR SELECT USING (auth.uid() = id);

-- 4. Storage Policies
DROP POLICY IF EXISTS "Public Access Storage" ON storage.objects;
CREATE POLICY "Public Access Storage" ON storage.objects FOR SELECT USING ( bucket_id = 'exam-papers' );

DROP POLICY IF EXISTS "Auth Upload Storage" ON storage.objects;
CREATE POLICY "Auth Upload Storage" ON storage.objects FOR INSERT WITH CHECK ( bucket_id = 'exam-papers' AND auth.role() = 'authenticated' );

-- 5. Data Entry Policies (Auth users only)
DROP POLICY IF EXISTS "Auth Insert Schools" ON schools;
CREATE POLICY "Auth Insert Schools" ON schools FOR INSERT WITH CHECK (auth.role() = 'authenticated');

DROP POLICY IF EXISTS "Auth Insert Exams" ON exams;
CREATE POLICY "Auth Insert Exams" ON exams FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- 6. Students & Results Policies (Restored)
DROP POLICY IF EXISTS "Public Read Students" ON students;
CREATE POLICY "Public Read Students" ON students FOR SELECT USING (true);

DROP POLICY IF EXISTS "Auth Insert Students" ON students;
CREATE POLICY "Auth Insert Students" ON students FOR INSERT WITH CHECK (auth.role() = 'authenticated');

DROP POLICY IF EXISTS "Public Read Results" ON results;
CREATE POLICY "Public Read Results" ON results FOR SELECT USING (true);

DROP POLICY IF EXISTS "Auth Insert Results" ON results;
CREATE POLICY "Auth Insert Results" ON results FOR INSERT WITH CHECK (auth.role() = 'authenticated');

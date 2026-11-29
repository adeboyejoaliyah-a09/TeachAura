CREATE TYPE "LessonMaterialType" AS ENUM ('lesson_note', 'lesson_plan');

CREATE UNIQUE INDEX "classes_owner_id_id_key" ON "classes"("owner_id", "id");
CREATE UNIQUE INDEX "subjects_owner_id_id_key" ON "subjects"("owner_id", "id");

CREATE TABLE "lessons" (
    "id" UUID NOT NULL,
    "owner_id" UUID NOT NULL,
    "class_id" UUID NOT NULL,
    "subject_id" UUID NOT NULL,
    "material_type" "LessonMaterialType" NOT NULL,
    "title" VARCHAR(200) NOT NULL,
    "topic" VARCHAR(200) NOT NULL,
    "content" JSONB NOT NULL,
    "version" INTEGER NOT NULL DEFAULT 1,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "lessons_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "assessments" (
    "id" UUID NOT NULL,
    "owner_id" UUID NOT NULL,
    "class_id" UUID NOT NULL,
    "subject_id" UUID NOT NULL,
    "title" VARCHAR(200) NOT NULL,
    "topic" VARCHAR(200) NOT NULL,
    "total_marks" INTEGER,
    "duration_minutes" INTEGER,
    "content" JSONB NOT NULL,
    "version" INTEGER NOT NULL DEFAULT 1,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "assessments_pkey" PRIMARY KEY ("id")
);

CREATE INDEX "lessons_owner_id_updated_at_idx" ON "lessons"("owner_id", "updated_at");
CREATE INDEX "lessons_owner_id_deleted_at_idx" ON "lessons"("owner_id", "deleted_at");
CREATE INDEX "lessons_class_id_idx" ON "lessons"("class_id");
CREATE INDEX "lessons_subject_id_idx" ON "lessons"("subject_id");

CREATE INDEX "assessments_owner_id_updated_at_idx" ON "assessments"("owner_id", "updated_at");
CREATE INDEX "assessments_owner_id_deleted_at_idx" ON "assessments"("owner_id", "deleted_at");
CREATE INDEX "assessments_class_id_idx" ON "assessments"("class_id");
CREATE INDEX "assessments_subject_id_idx" ON "assessments"("subject_id");

ALTER TABLE "lessons"
    ADD CONSTRAINT "lessons_version_positive" CHECK ("version" > 0),
    ADD CONSTRAINT "lessons_owner_id_fkey" FOREIGN KEY ("owner_id") REFERENCES "teachers"("id") ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT "lessons_owner_id_class_id_fkey" FOREIGN KEY ("owner_id", "class_id") REFERENCES "classes"("owner_id", "id") ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT "lessons_owner_id_subject_id_fkey" FOREIGN KEY ("owner_id", "subject_id") REFERENCES "subjects"("owner_id", "id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "assessments"
    ADD CONSTRAINT "assessments_version_positive" CHECK ("version" > 0),
    ADD CONSTRAINT "assessments_total_marks_positive" CHECK ("total_marks" IS NULL OR "total_marks" > 0),
    ADD CONSTRAINT "assessments_duration_positive" CHECK ("duration_minutes" IS NULL OR "duration_minutes" > 0),
    ADD CONSTRAINT "assessments_owner_id_fkey" FOREIGN KEY ("owner_id") REFERENCES "teachers"("id") ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT "assessments_owner_id_class_id_fkey" FOREIGN KEY ("owner_id", "class_id") REFERENCES "classes"("owner_id", "id") ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT "assessments_owner_id_subject_id_fkey" FOREIGN KEY ("owner_id", "subject_id") REFERENCES "subjects"("owner_id", "id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "lessons" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "lessons" FORCE ROW LEVEL SECURITY;
CREATE POLICY "lessons_owner_access" ON "lessons"
    USING ("owner_id" = NULLIF(current_setting('app.teacher_id', true), '')::uuid)
    WITH CHECK ("owner_id" = NULLIF(current_setting('app.teacher_id', true), '')::uuid);

ALTER TABLE "assessments" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "assessments" FORCE ROW LEVEL SECURITY;
CREATE POLICY "assessments_owner_access" ON "assessments"
    USING ("owner_id" = NULLIF(current_setting('app.teacher_id', true), '')::uuid)
    WITH CHECK ("owner_id" = NULLIF(current_setting('app.teacher_id', true), '')::uuid);

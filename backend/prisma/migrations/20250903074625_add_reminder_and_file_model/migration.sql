/*
  Warnings:

  - You are about to drop the column `messageId` on the `File` table. All the data in the column will be lost.
  - You are about to drop the column `url` on the `File` table. All the data in the column will be lost.
  - You are about to drop the column `reminder` on the `Task` table. All the data in the column will be lost.
  - Made the column `size` on table `File` required. This step will fail if there are existing NULL values in that column.
  - Made the column `targetType` on table `File` required. This step will fail if there are existing NULL values in that column.
  - Made the column `targetId` on table `File` required. This step will fail if there are existing NULL values in that column.
  - Made the column `bucket` on table `File` required. This step will fail if there are existing NULL values in that column.
  - Made the column `contentType` on table `File` required. This step will fail if there are existing NULL values in that column.
  - Made the column `objectKey` on table `File` required. This step will fail if there are existing NULL values in that column.

*/
-- DropForeignKey
ALTER TABLE "File" DROP CONSTRAINT "File_messageId_fkey";

-- AlterTable
ALTER TABLE "File" DROP COLUMN "messageId",
DROP COLUMN "url",
ALTER COLUMN "size" SET NOT NULL,
ALTER COLUMN "targetType" SET NOT NULL,
ALTER COLUMN "targetId" SET NOT NULL,
ALTER COLUMN "bucket" SET NOT NULL,
ALTER COLUMN "contentType" SET NOT NULL,
ALTER COLUMN "objectKey" SET NOT NULL;

-- AlterTable
ALTER TABLE "Task" DROP COLUMN "reminder";

-- CreateTable
CREATE TABLE "Reminder" (
    "id" TEXT NOT NULL,
    "taskId" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "dueDate" TIMESTAMP(3) NOT NULL,
    "status" TEXT NOT NULL,
    "subject" TEXT,
    "bodyText" TEXT,
    "bodyHtml" TEXT,
    "sentAt" TIMESTAMP(3),

    CONSTRAINT "Reminder_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "Reminder_taskId_idx" ON "Reminder"("taskId");

-- AddForeignKey
ALTER TABLE "Reminder" ADD CONSTRAINT "Reminder_taskId_fkey" FOREIGN KEY ("taskId") REFERENCES "Task"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

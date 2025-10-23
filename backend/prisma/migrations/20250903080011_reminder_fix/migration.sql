/*
  Warnings:

  - The values [MEMBER] on the enum `RoleProject` will be removed. If these variants are still used in the database, this will fail.
  - The values [OBSERVER] on the enum `RoleTask` will be removed. If these variants are still used in the database, this will fail.
  - You are about to drop the column `conversationId` on the `Message` table. All the data in the column will be lost.
  - You are about to drop the column `deletedAt` on the `Message` table. All the data in the column will be lost.
  - You are about to drop the column `deletedByUserId` on the `Message` table. All the data in the column will be lost.
  - You are about to drop the column `read` on the `Message` table. All the data in the column will be lost.
  - You are about to drop the column `status` on the `Message` table. All the data in the column will be lost.
  - You are about to drop the column `bodyHtml` on the `Reminder` table. All the data in the column will be lost.
  - You are about to drop the column `bodyText` on the `Reminder` table. All the data in the column will be lost.
  - You are about to drop the column `dueDate` on the `Reminder` table. All the data in the column will be lost.
  - You are about to drop the column `sentAt` on the `Reminder` table. All the data in the column will be lost.
  - You are about to drop the column `taskId` on the `Reminder` table. All the data in the column will be lost.
  - You are about to drop the column `unreadMessageCounts` on the `User` table. All the data in the column will be lost.
  - You are about to drop the `ArchivedConversation` table. If the table is not empty, all the data it contains will be lost.
  - You are about to drop the `Conversation` table. If the table is not empty, all the data it contains will be lost.
  - You are about to drop the `UserBlock` table. If the table is not empty, all the data it contains will be lost.
  - You are about to drop the `UserConversationSettings` table. If the table is not empty, all the data it contains will be lost.
  - Made the column `role` on table `Invitation` required. This step will fail if there are existing NULL values in that column.
  - Made the column `content` on table `Message` required. This step will fail if there are existing NULL values in that column.
  - Added the required column `body_html` to the `Reminder` table without a default value. This is not possible if the table is not empty.
  - Added the required column `body_text` to the `Reminder` table without a default value. This is not possible if the table is not empty.
  - Added the required column `due_date` to the `Reminder` table without a default value. This is not possible if the table is not empty.
  - Added the required column `sent_at` to the `Reminder` table without a default value. This is not possible if the table is not empty.
  - Added the required column `task_id` to the `Reminder` table without a default value. This is not possible if the table is not empty.
  - Made the column `subject` on table `Reminder` required. This step will fail if there are existing NULL values in that column.

*/
-- AlterEnum
BEGIN;
CREATE TYPE "RoleProject_new" AS ENUM ('ADMIN', 'COLLABORATOR', 'VIEWER');
ALTER TABLE "ProjectMember" ALTER COLUMN "role" TYPE "RoleProject_new" USING ("role"::text::"RoleProject_new");
ALTER TYPE "RoleProject" RENAME TO "RoleProject_old";
ALTER TYPE "RoleProject_new" RENAME TO "RoleProject";
DROP TYPE "RoleProject_old";
COMMIT;

-- AlterEnum
BEGIN;
CREATE TYPE "RoleTask_new" AS ENUM ('ASSIGNEE', 'VIEWER');
ALTER TABLE "TaskMember" ALTER COLUMN "role" DROP DEFAULT;
ALTER TABLE "TaskMember" ALTER COLUMN "role" TYPE "RoleTask_new" USING ("role"::text::"RoleTask_new");
ALTER TYPE "RoleTask" RENAME TO "RoleTask_old";
ALTER TYPE "RoleTask_new" RENAME TO "RoleTask";
DROP TYPE "RoleTask_old";
ALTER TABLE "TaskMember" ALTER COLUMN "role" SET DEFAULT 'ASSIGNEE';
COMMIT;

-- DropForeignKey
ALTER TABLE "ArchivedConversation" DROP CONSTRAINT "ArchivedConversation_conversationId_fkey";

-- DropForeignKey
ALTER TABLE "ArchivedConversation" DROP CONSTRAINT "ArchivedConversation_userId_fkey";

-- DropForeignKey
ALTER TABLE "Conversation" DROP CONSTRAINT "Conversation_participantAId_fkey";

-- DropForeignKey
ALTER TABLE "Conversation" DROP CONSTRAINT "Conversation_participantBId_fkey";

-- DropForeignKey
ALTER TABLE "Message" DROP CONSTRAINT "Message_conversationId_fkey";

-- DropForeignKey
ALTER TABLE "Reminder" DROP CONSTRAINT "Reminder_taskId_fkey";

-- DropForeignKey
ALTER TABLE "UserBlock" DROP CONSTRAINT "UserBlock_blockedId_fkey";

-- DropForeignKey
ALTER TABLE "UserBlock" DROP CONSTRAINT "UserBlock_blockerId_fkey";

-- DropForeignKey
ALTER TABLE "UserConversationSettings" DROP CONSTRAINT "UserConversationSettings_conversationId_fkey";

-- DropForeignKey
ALTER TABLE "UserConversationSettings" DROP CONSTRAINT "UserConversationSettings_userId_fkey";

-- DropIndex
DROP INDEX "Reminder_taskId_idx";

-- AlterTable
ALTER TABLE "Invitation" ALTER COLUMN "status" SET DEFAULT 'PENDING',
ALTER COLUMN "role" SET NOT NULL,
ALTER COLUMN "role" SET DEFAULT 'VIEWER';

-- AlterTable
ALTER TABLE "Message" DROP COLUMN "conversationId",
DROP COLUMN "deletedAt",
DROP COLUMN "deletedByUserId",
DROP COLUMN "read",
DROP COLUMN "status",
ALTER COLUMN "content" SET NOT NULL;

-- AlterTable
ALTER TABLE "Reminder" DROP COLUMN "bodyHtml",
DROP COLUMN "bodyText",
DROP COLUMN "dueDate",
DROP COLUMN "sentAt",
DROP COLUMN "taskId",
ADD COLUMN     "body_html" TEXT NOT NULL,
ADD COLUMN     "body_text" TEXT NOT NULL,
ADD COLUMN     "due_date" TIMESTAMP(3) NOT NULL,
ADD COLUMN     "sent_at" TIMESTAMP(3) NOT NULL,
ADD COLUMN     "task_id" TEXT NOT NULL,
ALTER COLUMN "subject" SET NOT NULL;

-- AlterTable
ALTER TABLE "Task" ADD COLUMN     "reminder" TEXT;

-- AlterTable
ALTER TABLE "User" DROP COLUMN "unreadMessageCounts";

-- DropTable
DROP TABLE "ArchivedConversation";

-- DropTable
DROP TABLE "Conversation";

-- DropTable
DROP TABLE "UserBlock";

-- DropTable
DROP TABLE "UserConversationSettings";

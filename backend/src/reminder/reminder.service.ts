import { Injectable } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';
import * as nodemailer from 'nodemailer';
import { PrismaService } from 'src/prisma.service';

@Injectable()
export class ReminderService {
  constructor(private prisma: PrismaService) {}

  private transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: {
      user: process.env.EMAIL_USER,
      pass: process.env.EMAIL_PASS,
    },
  });

  @Cron(CronExpression.EVERY_5_MINUTES)
  async handleReminders() {
    const now = new Date();

    // Tâches expirées non complétées
    const expiredTasks = await this.prisma.task.findMany({
      where: { dueDate: { lt: now }, isComplete: false },
      include: { assignees: { include: { user: true } } },
    });

    for (const task of expiredTasks) {
      const recipients = task.assignees
        .map(a => a.user?.email)
        .filter((e): e is string => !!e);

      for (const email of recipients) {
        const expiredId = `rem-expired-${task.id}-${email}`;
        const existing = await this.prisma.reminder.findUnique({ where: { id: expiredId } });
        if (!existing) {
          const svgExpiredIcon = `
            <svg width="24" height="24" style="margin-right:8px;" xmlns="http://www.w3.org/2000/svg" fill="#c00" viewBox="0 0 24 24">
              <path d="M12 2a10 10 0 100 20 10 10 0 000-20zm1 11h4v-2h-6V5h-2v8h4z"/>
            </svg>
          `;
          await this.prisma.reminder.create({
            data: {
              id: expiredId,
              task_id: task.id,
              email,
              due_date: now,
              status: 'pending',
              subject: `Task expired: ${task.title}`,
              body_text: `The task "${task.title}" has expired and is not completed.`,
              body_html: `
                <div style="font-family:sans-serif; background:#ffe6e6; padding:16px; border-radius:8px; display:flex; align-items:center;">
                  ${svgExpiredIcon}
                  <div>
                    <h2 style="color:#c00; margin:0;">Task Expired</h2>
                    <p>Your task <strong>${task.title}</strong> has <strong>expired</strong> and is <strong>not completed</strong>.</p>
                    <p style="font-size:0.85rem; color:#555;">Please update the task status or take action immediately.</p>
                  </div>
                </div>
              `,
              sent_at: new Date(0),
            },
          });
        }
      }
    }

    // Envoi de tous les reminders "pending"
    const reminders = await this.prisma.reminder.findMany({
      where: { status: 'pending', due_date: { lte: now } },
    });

    for (const reminder of reminders) {
      try {
        await this.transporter.sendMail({
          from: `"Scrinity" <${process.env.EMAIL_USER}>`,
          to: reminder.email,
          subject: reminder.subject,
          text: reminder.body_text,
          html: reminder.body_html,
        });

        await this.prisma.reminder.update({
          where: { id: reminder.id },
          data: { status: 'sent', sent_at: new Date() },
        });

        console.log(`Email sent to ${reminder.email} for reminder ${reminder.id}`);
      } catch (err) {
        console.error(`Error sending reminder ${reminder.id}`, err);
      }
    }
  }
}

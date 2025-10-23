import { Injectable, NotFoundException } from '@nestjs/common';
import { CreateTaskDto } from './dto/create-task.dto';
import { UpdateTaskDto } from './dto/update-task.dto';
import { PrismaService } from 'src/prisma.service';
import { TaskResponseDto } from './dto/task-response.dto';
import { ProjectsService } from 'src/projects/projects.service';

@Injectable()
export class TasksService {
  constructor(private prisma: PrismaService, private projectsService: ProjectsService){}

  async create(dto: CreateTaskDto): Promise<TaskResponseDto>  {
    const task = await this.prisma.task.create({
      data:{
        title: dto.title,
        description: dto.description ?? null,
        startDate: dto.startDate ? new Date(dto.startDate) : null,
        dueDate: dto.dueDate ? new Date(dto.dueDate) : null,
        projectId: dto.projectId,
        columnId: dto.columnId,
      }
    })
    return task;
  }

  async findAll(userId): Promise<TaskResponseDto[]> {
    const projects = await this.projectsService.findAll(userId);
    if (projects.length === 0) return [];

    const taskPromises = projects.map((project) =>
      this.prisma.task.findMany({ where: { projectId: project.id } })
    );

    const allTasks = await Promise.all(taskPromises);

    return allTasks.flat(); 
  }

  async findOne(id: string) {
    const task = await this.prisma.task.findUnique({
      where: {id: id}
    })

    if(!task){
      throw new NotFoundException("Task not found")
    }

    return task;
  }
  
  // async update(id: string, dto: UpdateTaskDto): Promise<TaskResponseDto> {
  //   const task = await this.prisma.task.findUnique({
  //     where: {
  //       id
  //     }
  //   })
    
  //   if(!task){
  //     throw new NotFoundException("Task not found")
  //   }

  //   const updated = await this.prisma.task.update({
  //     where: {
  //       id
  //     },
  //     data: {
  //       ...dto,
  //       startDate: dto.startDate ? new Date(dto.startDate) : task.startDate,
  //       dueDate: dto.dueDate ? new Date(dto.dueDate) : task.dueDate,
  //     }
  //   })
  //   return updated;
  // }

  async update(id: string, dto: UpdateTaskDto): Promise<TaskResponseDto> {
    const task = await this.prisma.task.findUnique({
      where: { id },
      include: { assignees: { include: { user: true } } },
    });
    if (!task) throw new NotFoundException("Task not found");

    const updated = await this.prisma.task.update({
      where: { id },
      data: {
        ...dto,
        startDate: dto.startDate ? new Date(dto.startDate) : (dto.startDate == null ? null: task.startDate),
        dueDate: dto.dueDate ? new Date(dto.dueDate) : task.dueDate,
        isComplete: dto.isComplete ?? task.isComplete,
      },
      include: { assignees: { include: { user: true } } },
    });

    const now = new Date();
    const recipients = updated.assignees
      .map(a => a.user?.email)
      .filter((e): e is string => !!e);

    if (recipients.length === 0) return updated;

    // Supprime anciens reminders si none ou complet
    if (!updated.reminder || updated.reminder === "none" || updated.isComplete) {
      await this.prisma.reminder.deleteMany({
        where: { task_id: updated.id, status: "pending" },
      });
      return updated;
    }

    await this.prisma.reminder.deleteMany({
      where: { task_id: updated.id, status: "pending" },
    });

    const applyOffset = (base: Date, kind: "1d" | "1h" | "10m"): Date => {
      const d = new Date(base);
      if (kind === "1d") d.setDate(d.getDate() - 1);
      if (kind === "1h") d.setHours(d.getHours() - 1);
      if (kind === "10m") d.setMinutes(d.getMinutes() - 10);
      return d;
    };

    const START_REMINDER_MINUTES = 60;

    // Reminder avant start
    if (updated.startDate && updated.startDate > now) {
      const startReminderDate = new Date(updated.startDate);
      startReminderDate.setMinutes(startReminderDate.getMinutes() - START_REMINDER_MINUTES);

      if (startReminderDate > now) {
        for (const email of recipients) {
          const startId = `rem-start-${updated.id}-${email}`;
          const svgStartIcon = `
            <svg width="24" height="24" style="margin-right:8px;" xmlns="http://www.w3.org/2000/svg" fill="#0a7" viewBox="0 0 24 24">
              <path d="M12 2a10 10 0 100 20 10 10 0 000-20zm1 11h4v-2h-6V5h-2v8h4z"/>
            </svg>
          `;
          await this.prisma.reminder.upsert({
            where: { id: startId },
            update: {
              due_date: startReminderDate,
              status: "pending",
              subject: `Task starts soon: ${updated.title}`,
              body_text: `Your task "${updated.title}" starts soon.`,
              body_html: `
                <div style="font-family:sans-serif; background:#e6ffed; padding:16px; border-radius:8px; display:flex; align-items:center;">
                  ${svgStartIcon}
                  <div>
                    <h2 style="color:#0a7; margin:0;">Task starting soon</h2>
                    <p style="margin:0;">Your task <strong>${updated.title}</strong> will start shortly.</p>
                  </div>
                </div>
              `,
            },
            create: {
              id: startId,
              task_id: updated.id,
              email,
              due_date: startReminderDate,
              status: "pending",
              subject: `Task starts soon: ${updated.title}`,
              body_text: `Your task "${updated.title}" starts soon.`,
              body_html: `
                <div style="font-family:sans-serif; background:#e6ffed; padding:16px; border-radius:8px; display:flex; align-items:center;">
                  ${svgStartIcon}
                  <div>
                    <h2 style="color:#0a7; margin:0;">Task starting soon</h2>
                    <p style="margin:0;">Your task <strong>${updated.title}</strong> will start shortly.</p>
                  </div>
                </div>
              `,
              sent_at: new Date(0),
            },
          });
        }
      }
    }

    // Reminder avant due
    if (updated.dueDate && updated.dueDate > now && ["1d", "1h", "10m"].includes(updated.reminder)) {
      const dueReminderDate = applyOffset(new Date(updated.dueDate), updated.reminder as "1d" | "1h" | "10m");
      if (dueReminderDate > now) {
        for (const email of recipients) {
          const dueId = `rem-due-${updated.id}-${email}`;
          const svgDueIcon = `
            <svg width="24" height="24" style="margin-right:8px;" xmlns="http://www.w3.org/2000/svg" fill="#c60" viewBox="0 0 24 24">
              <path d="M12 2L15 8h6l-4.5 4 2 6-5-3-5 3 2-6-4.5-4h6z"/>
            </svg>
          `;
          await this.prisma.reminder.upsert({
            where: { id: dueId },
            update: {
              due_date: dueReminderDate,
              status: "pending",
              subject: `Upcoming deadline: ${updated.title}`,
              body_text: `Reminder: the task "${updated.title}" is due soon.`,
              body_html: `
                <div style="font-family:sans-serif; background:#fff8e6; padding:16px; border-radius:8px; display:flex; align-items:center;">
                  ${svgDueIcon}
                  <div>
                    <h2 style="color:#c60; margin:0;">Upcoming deadline</h2>
                    <p style="margin:0;">The task <strong>${updated.title}</strong> is due soon. Prepare accordingly.</p>
                  </div>
                </div>
              `,
            },
            create: {
              id: dueId,
              task_id: updated.id,
              email,
              due_date: dueReminderDate,
              status: "pending",
              subject: `Upcoming deadline: ${updated.title}`,
              body_text: `Reminder: the task "${updated.title}" is due soon.`,
              body_html: `
                <div style="font-family:sans-serif; background:#fff8e6; padding:16px; border-radius:8px; display:flex; align-items:center;">
                  ${svgDueIcon}
                  <div>
                    <h2 style="color:#c60; margin:0;">Upcoming deadline</h2>
                    <p style="margin:0;">The task <strong>${updated.title}</strong> is due soon. Prepare accordingly.</p>
                  </div>
                </div>
              `,
              sent_at: new Date(0),
            },
          });
        }
      }
    }

    return updated;
  }


  async remove(id: string) {
    const task = await this.prisma.task.findUnique({
      where: {
        id
      }
    })
    
    
    if(!task){
      throw new NotFoundException("Task not found")
    }
    await this.prisma.taskTag.deleteMany({
      where: {
        taskId: id
      }
    })
    await this.prisma.task.delete({
      where:{
        id
      }
    })


    return {message: "Task deleted successfully"};
  }
}

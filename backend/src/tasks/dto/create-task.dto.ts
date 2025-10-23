export class CreateTaskDto {
    title: string
    description: string | null
    startDate: Date | null
    dueDate: Date | null
    projectId: string
    columnId: string
    
}

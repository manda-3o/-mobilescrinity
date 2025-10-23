export class TaskResponseDto {
    id: string
    title: string
    description: string | null
    startDate: Date | null
    dueDate: Date | null
    projectId: string
    columnId: string
}

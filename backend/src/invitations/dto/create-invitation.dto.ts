import { CibleInvitation, RoleProject, RoleWorkspace, StatusInvitation, TypeInvitation } from "generated/prisma"


export class CreateInvitationDto {
     inviterId: string
     inviteeId: string | null
     targetType: CibleInvitation
     targetId:  string
     type: TypeInvitation
     expireDate: Date | null
     role?: RoleWorkspace | RoleProject
}

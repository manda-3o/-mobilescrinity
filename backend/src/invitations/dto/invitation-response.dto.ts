
import { User, CibleInvitation, StatusInvitation, TypeInvitation, RoleWorkspace, RoleProject } from "generated/prisma"

export class InvitationResponseDto {
    id: string
    inviterId: string
    inviteeId: string | null
    targetType: CibleInvitation
    targetId:  string
    type: TypeInvitation
    sentDate: Date
    expireDate: Date | null
    status: StatusInvitation 
    inviter?: User | null
    invitee?: User | null
    targetName?: string | null
    role?: RoleWorkspace | RoleProject
}

import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { CreateInvitationDto } from './dto/create-invitation.dto';
import { UpdateInvitationDto } from './dto/update-invitation.dto';
import { PrismaService } from 'src/prisma.service';
import { InvitationResponseDto } from './dto/invitation-response.dto';
import { CibleInvitation, RoleProject, RoleWorkspace, StatusInvitation, TypeInvitation } from 'generated/prisma';

@Injectable()
export class InvitationsService {
  constructor(private prisma: PrismaService) {}

  async create(dto: CreateInvitationDto, inviterId): Promise<InvitationResponseDto> {
    const invitation = await this.prisma.invitation.create({ data: {
      ...dto, 
      inviterId,
      type: TypeInvitation.LINK 
    }});

    return {
      ...invitation,
      role: this.castRole(invitation.role, invitation.targetType),
      type: "LINK"
    };
  }

  async send(inviterId: string, invites: CreateInvitationDto[]): Promise<InvitationResponseDto[]> {
    const invitations = await Promise.all(
      invites.map(async (invite) => {
        const invitation = await this.prisma.invitation.create({
          data: { ...invite, inviterId },
        });

        return {
          ...invitation,
          role: this.castRole(invitation.role, invitation.targetType),
        };
      })
    );

    return invitations;
  }

  async accept(invitation: InvitationResponseDto, inviteeId: string) {
    console.log("Invitation is", invitation)
    const record = await this.prisma.invitation.findUnique({
      where: { id: invitation.id },
    });

    if (!record) {
      throw new NotFoundException('Invitation does not exist');
    }

    // On accepte cette invitation
    await this.prisma.invitation.update({
      where: { id: invitation.id },
      data: { status: StatusInvitation.ACCEPTED },
    });

    // On accepte toutes les autres invitations en attente vers la même cible et le même invité
    await this.prisma.invitation.updateMany({
      where: {
        id: { not: invitation.id }, // éviter de dupliquer la mise à jour
        inviteeId: inviteeId,
        targetId: invitation.targetId,
        targetType: invitation.targetType,
        status: StatusInvitation.PENDING,
      },
      data: {
        status: StatusInvitation.ACCEPTED,
      },
    });

    const { targetType, targetId, role } = invitation;

    if (targetType === CibleInvitation.WORKSPACE) {
      const validRole = Object.values(RoleWorkspace).includes(role as RoleWorkspace)
        ? (role as RoleWorkspace)
        : RoleWorkspace.VIEWER;

      return await this.prisma.workspaceMember.create({
        data: {
          userId: inviteeId,
          role: validRole,
          workspaceId: targetId,
        },
      });

    } else if (targetType === CibleInvitation.PROJECT) {
      const validRole = Object.values(RoleProject).includes(role as RoleProject)
        ? (role as RoleProject)
        : RoleProject.VIEWER;

      return await this.prisma.projectMember.create({
        data: {
          userId: inviteeId,
          role: validRole,
          projectId: targetId,
        },
      });

    } else {
      throw new BadRequestException('Unknown invitation target type');
    }
  }

  async getCount(userId: string){
    const invitations = await this.prisma.invitation.findMany({
      where: {
        status: "PENDING",
        OR: [
          { inviteeId: userId }
        ]
      }
    })
    const count  = invitations.length
    console.log("Invitation count is", count)
    return count
  }

  async decline(invitation: InvitationResponseDto) {
    const record = await this.prisma.invitation.findUnique({
      where: { id: invitation.id },
    });

    if (!record) {
      throw new NotFoundException('Invitation does not exist');
    }

    if (record.status !== StatusInvitation.PENDING) {
      throw new BadRequestException('Invitation is already handled');
    }

    await this.prisma.invitation.update({
      where: { id: invitation.id },
      data: {
        status: StatusInvitation.DECLINED,
      },
    });
  }

  async join(user, invitation: InvitationResponseDto){
    
  }

  async findAll(userId: string): Promise<InvitationResponseDto[]> {
    const invitations = await this.prisma.invitation.findMany({
      where: {
        OR: [{ inviteeId: userId }, { inviterId: userId }],
      },
      include: {
        invitee: true,
        inviter: true,
      },
    });

    const enrichedInvitations = await Promise.all(
      invitations.map(async (inv) => {
        let targetName: string | null = null;

        if (inv.targetType === CibleInvitation.WORKSPACE) {
          const workspace = await this.prisma.workspace.findUnique({
            where: { id: inv.targetId },
            select: { name: true },
          });
          targetName = workspace?.name ?? null;
        } else if (inv.targetType === CibleInvitation.PROJECT) {
          const project = await this.prisma.project.findUnique({
            where: { id: inv.targetId },
            select: { title: true },
          });
          targetName = project?.title ?? null;
        }

        return {
          ...inv,
          targetName,
          role: this.castRole(inv.role, inv.targetType),
        };
      })
    );

    return enrichedInvitations;
  }

  async update(id: string, dto: UpdateInvitationDto): Promise<InvitationResponseDto> {
    const invitation = await this.prisma.invitation.findUnique({ where: { id } });

    if (!invitation) {
      throw new NotFoundException('Invitation does not exist');
    }

    const updated = await this.prisma.invitation.update({
      where: { id },
      data: dto,
    });

    return {
      ...updated,
      role: this.castRole(updated.role, updated.targetType),
    };
  }

  async remove(id: string): Promise<any> {
    const invitation = await this.prisma.invitation.findUnique({ where: { id } });

    if (!invitation) {
      throw new NotFoundException('Invitation does not exist');
    }

    await this.prisma.invitation.delete({ where: { id } });

    return { message: 'Invitation deleted successfully' };
  }

  async verifyLink(id: string): Promise<InvitationResponseDto> {
    const invitation = await this.prisma.invitation.findUnique({
      where: { id },
    });

    if (!invitation || invitation.status !== 'PENDING') {
      throw new NotFoundException('Invitation link is invalid or expired');
    }

    return {
      ...invitation,
      role: this.castRole(invitation.role, invitation.targetType),
      type: invitation.type,
    };
  }

  async joinWithPassword(id: string, password: string, userId: string) {
    const invitation = await this.prisma.invitation.findUnique({ where: { id } });

    if (!invitation) throw new NotFoundException('Invitation not found');

    if (invitation.expireDate && new Date(invitation.expireDate) < new Date()) {
      throw new BadRequestException('Invitation has expired');
    }
    
    if (invitation.password && invitation.password !== password) {
      throw new BadRequestException('Invalid password');
    }

    const role = this.castRole(invitation.role, invitation.targetType);

    if (invitation.targetType === CibleInvitation.WORKSPACE) {
      const validRole = Object.values(RoleWorkspace).includes(role as RoleWorkspace)
        ? (role as RoleWorkspace)
        : RoleWorkspace.VIEWER;

      return await this.prisma.workspaceMember.create({
        data: {
          userId,
          role: validRole,
          workspaceId: invitation.targetId,
        },
      });

    } else if (invitation.targetType === CibleInvitation.PROJECT) {
      const validRole = Object.values(RoleProject).includes(role as RoleProject)
        ? (role as RoleProject)
        : RoleProject.VIEWER;

      return await this.prisma.projectMember.create({
        data: {
          userId,
          role: validRole,
          projectId: invitation.targetId,
        },
      });

    } else {
      throw new BadRequestException('Unknown invitation target type');
    }
  }






  private castRole(
    raw: string | null,
    targetType: CibleInvitation
  ): RoleWorkspace | RoleProject | undefined {
    if (!raw) return undefined;

    if (targetType === CibleInvitation.WORKSPACE && Object.values(RoleWorkspace).includes(raw as RoleWorkspace)) {
      return raw as RoleWorkspace;
    }

    if (targetType === CibleInvitation.PROJECT && Object.values(RoleProject).includes(raw as RoleProject)) {
      return raw as RoleProject;
    }

    return undefined;
  }
}

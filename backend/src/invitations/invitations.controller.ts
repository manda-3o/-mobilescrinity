import { Controller, Get, Post, Body, Patch, Param, Delete, UseGuards, Req } from '@nestjs/common';
import { InvitationsService } from './invitations.service';
import { CreateInvitationDto } from './dto/create-invitation.dto';
import { UpdateInvitationDto } from './dto/update-invitation.dto';
import { ClerkAuthGuard } from 'src/clerk-auth.guard';
import { InvitationResponseDto } from './dto/invitation-response.dto';

@Controller('invitations')
@UseGuards(ClerkAuthGuard)
export class InvitationsController {
  constructor(private readonly invitationsService: InvitationsService) {}

  @Post()
  create(@Body() createInvitationDto: CreateInvitationDto, @Req() req) {
    return this.invitationsService.create(createInvitationDto, req.user.id);
  }
  @Post('send')
  send(@Body() invites: CreateInvitationDto[], @Req() req){
    return this.invitationsService.send(req.user.id, invites)
  }

  @Post('accept')
  accept(@Body() invite: InvitationResponseDto, @Req() req){ 
    console.log("Controller invite", invite)
    return this.invitationsService.accept(invite, req.user.id)
  }

  @Post('decline')
  decline(@Body() invite: InvitationResponseDto, @Req() req){
    return this.invitationsService.decline(invite)
  }

  @Get("getCount")
  getCount(@Req() req){
    return this.invitationsService.getCount(req.user.id)
  }

  @Get(":userId")
  findAll(@Param('userId') userId: string, @Req() req) {
    return this.invitationsService.findAll(req.user.id);
  }

  @Patch(':id')
  update(
    @Param('id') id: string,
    @Body() updateInvitationDto: UpdateInvitationDto,
  ) {
    return this.invitationsService.update(id, updateInvitationDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.invitationsService.remove(id);
  }
  @Get('verify/:id')
  verifyInvitation(@Param('id') id: string) {
    return this.invitationsService.verifyLink(id);
  }

  @Post('join')
  joinWithPassword(@Body() body: { id: string; password: string }, @Req() req) {
    const user = req.user // si JWT guard actif
    return this.invitationsService.joinWithPassword(body.id, body.password, user?.id)
  }

}

import { Test, TestingModule } from '@nestjs/testing';
import { TaskMembersService } from './task-member.service';

describe('TaskMemberService', () => {
  let service: TaskMembersService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [TaskMembersService],
    }).compile();

    service = module.get<TaskMembersService>(TaskMembersService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});

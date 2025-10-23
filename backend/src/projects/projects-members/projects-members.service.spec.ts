import { Test, TestingModule } from '@nestjs/testing';
import { ProjectsMembersService } from './projects-members.service';

describe('ProjectsMembersService', () => {
  let service: ProjectsMembersService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [ProjectsMembersService],
    }).compile();

    service = module.get<ProjectsMembersService>(ProjectsMembersService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});

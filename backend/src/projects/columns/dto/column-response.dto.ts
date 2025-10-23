import { PartialType } from '@nestjs/mapped-types';
import { CreateColumnDto } from './create-column.dto';

export class ColumnResponseDto extends PartialType(CreateColumnDto) {
    id: string
}

import { Controller, Get } from '@nestjs/common';

@Controller()
export class AppController {
  @Get()
  health(): { status: string; service: string; version: string } {
    return { status: 'ok', service: 'AguaFix API', version: '1.0.0' };
  }
}

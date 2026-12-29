<?php

namespace App\Console\Commands;

use App\Services\TelegramBot;
use Illuminate\Console\Command;
use Illuminate\Support\Sleep;

class ListenToTelegram extends Command
{
    protected $signature = 'telegram:listen {--once : Check for messages one time only}';

    protected $description = 'Receive messages sent to the Telegram bot and link users to their chats';

    public function handle(TelegramBot $bot): int
    {
        if (! config('services.telegram.token')) {
            $this->error('TELEGRAM_BOT_TOKEN is missing from the .env file.');

            return self::FAILURE;
        }

        $this->info('The Telegram bot is listening. Press Ctrl+C to stop.');

        $offset = 0;

        do {
            $response = $bot->getUpdates($offset);

            if (! $response['ok']) {
                $this->error($response['description']);

                if (in_array($response['error_code'], [401, 404, 409])) {
                    return self::FAILURE;
                }

                Sleep::for(3)->seconds();

                continue;
            }

            foreach ($response['result'] as $update) {
                $offset = $update['update_id'] + 1;

                $bot->handleUpdate($update);
            }
        } while (! $this->option('once'));

        return self::SUCCESS;
    }
}

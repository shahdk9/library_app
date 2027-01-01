<?php

namespace App\Console\Commands;

use App\Models\BorrowRequestItem;
use App\Notifications\ReturnReminderNotification;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

class SendReturnReminders extends Command
{
    private const DAYS_BEFORE = 2;

    protected $signature = 'reminders:send';

    protected $description = 'Remind borrowers about books that must be returned soon';

    public function handle(): int
    {
        $items = BorrowRequestItem::with(['book', 'borrowRequest.user'])
            ->whereNull('reminded_at')
            ->whereColumn('returned_quantity', '<', 'quantity')
            ->whereDate('due_date', '>=', today())
            ->whereDate('due_date', '<=', today()->addDays(self::DAYS_BEFORE))
            ->whereHas('borrowRequest', fn ($query) => $query->whereIn('status', ['sent', 'received']))
            ->get();

        foreach ($items as $item) {
            DB::transaction(function () use ($item) {
                $item->reminded_at = now();
                $item->save();

                $item->borrowRequest->user->notify(new ReturnReminderNotification($item));
            });
        }

        $this->info("Reminders sent: {$items->count()}");

        return self::SUCCESS;
    }
}

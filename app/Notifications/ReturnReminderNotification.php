<?php

namespace App\Notifications;

use App\Models\BorrowRequestItem;
use Illuminate\Notifications\Notification;

class ReturnReminderNotification extends Notification
{
    public function __construct(private BorrowRequestItem $item)
    {
    }

    public function via(object $notifiable): array
    {
        return ['database'];
    }

    public function databaseType(object $notifiable): string
    {
        return 'return_reminder';
    }

    public function toArray(object $notifiable): array
    {
        return [
            'borrow_request_id' => $this->item->borrow_request_id,
            'book_id' => $this->item->book_id,
            'book_name' => $this->item->book->name,
            'due_date' => $this->item->due_date->toDateString(),
            'days_left' => (int) today()->diffInDays($this->item->due_date),
        ];
    }
}

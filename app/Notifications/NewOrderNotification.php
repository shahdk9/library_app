<?php

namespace App\Notifications;

use App\Models\BorrowRequest;
use Illuminate\Notifications\Notification;

class NewOrderNotification extends Notification
{
    public function __construct(private BorrowRequest $borrowRequest)
    {
    }

    public function via(object $notifiable): array
    {
        return ['database'];
    }

    public function databaseType(object $notifiable): string
    {
        return 'new_order';
    }

    public function toArray(object $notifiable): array
    {
        return [
            'borrow_request_id' => $this->borrowRequest->id,
            'borrower_name' => $this->borrowRequest->user->name,
        ];
    }
}

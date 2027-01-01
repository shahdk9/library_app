<?php

namespace App\Http\Controllers;

use App\Http\Resources\NotificationResource;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    public function index(Request $request)
    {
        $validated = $request->validate([
            'per_page' => ['sometimes', 'integer', 'min:1', 'max:100'],
        ]);

        $user = $request->user();

        return NotificationResource::collection(
            $user->notifications()->paginate($validated['per_page'] ?? 10)
        )->additional([
            'unread_count' => $user->unreadNotifications()->count(),
            'message' => 'Notifications retrieved successfully.',
        ]);
    }

    public function markAsRead(Request $request, string $notification)
    {
        $notification = $request->user()->notifications()->findOrFail($notification);

        $notification->markAsRead();

        return (new NotificationResource($notification))
            ->additional([
                'message' => 'Notification marked as read.',
            ]);
    }

    public function markAllAsRead(Request $request)
    {
        $request->user()->unreadNotifications()->update(['read_at' => now()]);

        return response()->json([
            'message' => 'All notifications marked as read.',
        ]);
    }
}

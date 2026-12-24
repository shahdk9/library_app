<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureUserIsOwner
{
    /**
     * Handle an incoming request.
     */
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->user()->role !== 'owner') {
            return response()->json([
                'message' => 'Only the library owner can do this.',
            ], 403);
        }

        return $next($request);
    }
}

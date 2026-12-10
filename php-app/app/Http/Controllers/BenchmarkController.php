<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class BenchmarkController extends Controller
{
    /** 1) Framework overhead: route + JSON response, no I/O. */
    public function hello(): JsonResponse
    {
        return response()->json([
            'framework' => 'Laravel PHP',
            'message' => 'Hello from Abd Almouhimen Shamout',
        ]);
    }

    /** 2) A typical API read: the 20 most viewed posts from SQLite. */
    public function posts(): JsonResponse
    {
        $posts = DB::table('posts')
            ->select(['id', 'title', 'author', 'views'])
            ->orderByDesc('views')
            ->limit(20)
            ->get();

        return response()->json($posts);
    }

    /** 3) CPU work: count the prime numbers below 20,000 (same loop in Rust). */
    public function compute(): JsonResponse
    {
        $limit = 20000;
        $primes = 0;

        for ($n = 2; $n < $limit; $n++) {
            if ($this->isPrime($n)) {
                $primes++;
            }
        }

        return response()->json(['framework' => 'Laravel PHP', 'limit' => $limit, 'primes' => $primes]);
    }

    private function isPrime(int $n): bool
    {
        for ($i = 2; $i * $i <= $n; $i++) {
            if ($n % $i === 0) {
                return false;
            }
        }

        return true;
    }
}

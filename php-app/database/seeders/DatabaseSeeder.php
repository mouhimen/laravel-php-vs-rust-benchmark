<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class DatabaseSeeder extends Seeder
{
    private const BODY = 'Laravel PHP vs Laravel Rust benchmark post. The same data, the same queries and the same JSON in both apps, so the only difference is the framework underneath.';

    public function run(): void
    {
        $rows = [];

        for ($i = 1; $i <= 1000; $i++) {
            $rows[] = [
                'title' => "Benchmark post #{$i}",
                'author' => 'Abd Almouhimen Shamout',
                'body' => self::BODY,
                'views' => ($i * 37) % 1000,
            ];
        }

        foreach (array_chunk($rows, 500) as $chunk) {
            DB::table('posts')->insert($chunk);
        }
    }
}

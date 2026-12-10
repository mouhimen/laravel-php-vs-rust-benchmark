use laravel::db::{self, col};
use laravel::prelude::*;
use serde::Serialize;
use serde_json::{Value, json};

#[derive(db::FromRow, Serialize)]
pub struct Post {
    id: i64,
    title: String,
    author: String,
    views: i64,
}

/// 1) Framework overhead: route + JSON response, no I/O.
pub async fn hello() -> Json<Value> {
    Json(json!({
        "framework": "Laravel Rust",
        "message": "Hello from Abd Almouhimen Shamout",
    }))
}

/// 2) A typical API read: the 20 most viewed posts from SQLite.
pub async fn posts() -> laravel::Result<Json<Vec<Post>>> {
    let posts: Vec<Post> = db::table("posts")
        .select(["id", "title", "author", "views"])
        .order_by(col("views").desc())
        .limit(20)
        .get()
        .await?;

    Ok(Json(posts))
}

/// 3) CPU work: count the prime numbers below 20,000 (same loop in PHP).
pub async fn compute() -> Json<Value> {
    let limit = 20_000u32;
    let primes = (2..limit).filter(|&n| is_prime(n)).count();

    Json(json!({ "framework": "Laravel Rust", "limit": limit, "primes": primes }))
}

fn is_prime(n: u32) -> bool {
    let mut i = 2;
    while i * i <= n {
        if n % i == 0 {
            return false;
        }
        i += 1;
    }
    true
}

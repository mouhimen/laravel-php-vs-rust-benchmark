use laravel::prelude::*;
use serde_json::json;

use crate::http::handlers::benchmark;

pub fn routes(route: &mut Router) {
    route.get("/version", async || Json(json!({ "laravel": laravel::VERSION })));

    route.get("/hello", benchmark::hello);
    route.get("/posts", benchmark::posts);
    route.get("/compute", benchmark::compute);
}

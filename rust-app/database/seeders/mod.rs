use laravel::db::{self, seeder, values};

const BODY: &str = "Laravel PHP vs Laravel Rust benchmark post. The same data, the same queries and the same JSON in both apps, so the only difference is the framework underneath.";

#[seeder(default, without_events)]
pub async fn database() -> laravel::Result<()> {
    let rows: Vec<_> = (1..=1000i64)
        .map(|i| {
            values! {
                title: format!("Benchmark post #{i}"),
                author: "Abd Almouhimen Shamout",
                body: BODY,
                views: (i * 37) % 1000,
            }
        })
        .collect();

    for chunk in rows.chunks(500) {
        db::table("posts").insert(chunk.to_vec()).await?;
    }

    Ok(())
}

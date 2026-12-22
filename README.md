# Pixy 

Anonymous imageboard example.

Requires: Rails 6.1, Ruby 3.2.2

* Clone the repo
* `cd` into the directory you just cloned
* `bundle install`
* `rails db:setup` (make sure that you have a local Postgres server running on port `5432`. If running in production, set the `DATABASE_URL` environment variable)
* `rails server`

You can also run the application with Docker:

```
docker build -t pixy .
docker run -p 3000:3000 --network host -it pixy
```


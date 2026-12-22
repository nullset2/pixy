FROM docker.io/library/ruby:3.2.2

WORKDIR /app

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
      build-essential \
      imagemagick \
      libpq-dev \
      nodejs \
      postgresql-client && \
    rm -rf /var/lib/apt/lists/*

RUN gem install bundler:2.4.10

COPY Gemfile Gemfile.lock ./
RUN bundle config set --local without 'development test' && \
    bundle install

COPY . /app

RUN RAILS_ENV=production SECRET_KEY_BASE=dummy bundle exec rake assets:precompile

EXPOSE 3000

CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]


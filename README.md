# README

ローカル起動手順
1. rails 8.0.4, ruby 3.3.9を用意する
2. `touch .env`でルートに.`env`を作成
3. `.env_sample`を参考に環境変数を設定する
4. `docker compose up -d`でpostgresを用意する
5. `docker compose ps`で立ち上げられてるか確認
6. `bundle install`でgemをインストールする
7. `bin/rails db:prepare`, `bin/rails db:seed`でデータを用意する
8. `bin/rails s`でサーバーを起動する

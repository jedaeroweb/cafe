
# Cafe – Simple Order System for Small Stores

> 카페·음식점·매점을 위한 **오픈소스 주문 관리 시스템** (Ruby on Rails)

[Live Demo](https://cafe.jedaeroweb.co.kr) · [Getting Started](#-getting-started) · [Issues](https://github.com/jedaeroweb/cafe/issues)

![Customer order screen](docs/images/order.png)

---

## 🔭 Overview

This repository contains a simple order system for small stores,
implemented using Ruby on Rails.

> 소규모 매장(카페, 음식점 등)을 위한  
> **가볍고 단순한 주문 관리 시스템**입니다.

It is intended for developers who want a minimal, real-world Rails app
that can be used as-is or adapted for specific shop environments.

> 실제 매장에서 바로 쓰거나  
> 필요에 맞게 커스터마이징할 수 있도록 설계되었습니다.

---

## 📄 Why this project?

Most existing order or POS systems are either:

- Over-engineered
- Expensive
- Difficult to customize

> 기능은 많지만 현장에서는 오히려 불편한 경우가 많습니다.

This project aims to be:

- Small and understandable
- Easy to deploy and operate
- Friendly to modification and extension

> **필요한 기능만, 유지보수하기 쉬운 구조**를 목표로 합니다.

---

## ✨ Features

- **Order screen** – pick products by category, adjust quantities, check out
- **Live order list** – new customer orders appear in the admin page without a refresh (Action Cable)
- **Counter orders** – staff can enter orders from the admin page
- **Products & categories** – with pictures and prices
- **Members & points** – manage customers and their points
- **Multiple branches** – separate products, members and payment methods per branch
- **Staff roles** – different permissions from owner to part-timer
- **4 languages** – Korean, English, Japanese, Simplified Chinese
- **Light / dark theme**, and a layout that works on mobile

> 고객 주문 화면, 실시간 주문 확인, 상품·회원·포인트 관리, 다중 지점, 직원 권한, 4개 국어를 지원합니다.

Payment methods (cash, card, points, ...) are **recorded** with each order.
Online payment gateways are not included.

> 결제 수단은 주문에 기록만 되며, PG(온라인 결제) 연동은 포함되어 있지 않습니다.

![Admin order screen](docs/images/admin.png)

---

## 👀 Demo

[Demo page](https://cafe.jedaeroweb.co.kr)

> 실제 동작 화면을 확인할 수 있는 데모 페이지입니다. 첫 화면의 **가입 없이 체험하기**를 누르면 가입 없이 주문 화면을 써볼 수 있습니다.

---

## 🚀 Getting Started

```bash
git clone https://github.com/jedaeroweb/cafe.git
cd cafe
bundle install
yarn install
yarn build:css
bin/rails db:create db:migrate db:seed
bin/rails server
```

then visit

http://localhost:3000

Click **SNS계정 없음** (no SNS account) on the login page and sign in with the sample account:

| Email | Password |
|---|---|
| `user1@jedaeroweb.co.kr` | `a12345` |

- Order screen: http://localhost:3000
- Admin page: http://localhost:3000/admin

> 로그인 화면에서 **SNS계정 없음**을 누른 뒤 위 샘플 계정으로 로그인하면
> 주문 화면과 관리자 화면을 모두 볼 수 있습니다.

In demo mode the **가입 없이 체험하기** (Try without signing up) button on the home page signs in as the demo member.
Set `DEMO_USER_EMAIL` to use another regular member. Admin accounts are refused.

> 데모 모드의 첫 화면에 있는 **가입 없이 체험하기**를 누르면 체험 회원으로 바로 로그인됩니다. 다른 회원을 쓰려면 `DEMO_USER_EMAIL`에 일반 회원 이메일을 설정하세요. 관리자 계정은 사용할 수 없습니다.

### Sign-up bot protection

Set `TURNSTILE_SITE_KEY` and `TURNSTILE_SECRET_KEY` to protect the sign-up form with [Cloudflare Turnstile](https://developers.cloudflare.com/turnstile/). It is off when the keys are empty.

> 회원가입 로봇 차단을 쓰려면 Cloudflare Turnstile 키를 설정하세요. 비워 두면 로봇 차단 없이 가입됩니다.

### Demo mode

Set `DEMO=true` in `.env` (copy [`.env.example`](.env.example)) and restart the server.
The member login (`/users/login`) and admin login (`/admins/login`) forms are then pre-filled, so visitors only press the login button.
The sample accounts are used by default. Use `DEMO_USER_LOGIN`, `DEMO_USER_PASSWORD`, `DEMO_ADMIN_LOGIN` and `DEMO_ADMIN_PASSWORD` to change them.

In demo mode `/` is an introduction page, with an FAQ (`/faqs`) and a manual (`/manual`) in the menu, and the order screen is at `/orders/new`. After login the menu is hidden and `/` opens the order screen. Otherwise `/` is the order screen and these pages do not exist. The texts are in `config/locales/support.*.yml`.

> 데모 모드에서는 첫 화면이 안내 페이지가 되고 메뉴에 자주 묻는 질문과 사용 설명서가 나옵니다. 주문 화면은 `/orders/new`입니다. 로그인하면 메뉴가 사라지고 첫 화면도 주문 화면이 됩니다.
> 데모 모드가 아니면 첫 화면이 주문 화면이고 안내 페이지는 열리지 않습니다.

> `.env`에 `DEMO=true`를 넣고 서버를 재시작하면 회원·관리자 로그인 폼이 채워져 로그인 버튼만 누르면 됩니다.
> 비밀번호가 누구에게나 보이므로 실제 회원 정보가 있는 서버에서는 켜지 마세요.

⚠️ Sample accounts are for local testing only. Remove them or change the passwords before going live.

> 샘플 계정은 테스트용입니다. 실제 운영 전에 반드시 삭제하거나 비밀번호를 변경하세요.

> 로컬 환경에서 바로 실행해볼 수 있습니다.

---

## 📌 Server Requirements

- Ruby 3.3 (tested), [Rails](https://rubyonrails.org/) 8.1
- Node.js and Yarn (to build CSS)
- ImageMagick (for product pictures)
- Redis (production only, for the live order list)

> Ruby 3.3, Rails 8.1 환경에서 동작을 확인했습니다.

## 🛠 Tech Stack

- Ruby on Rails
- MySQL / PostgreSQL / SQLite (any database supported by Rails)
- Hotwire (Turbo, Stimulus), Action Cable
- Bootstrap 5

## 🤝 Contributing

Bug reports, ideas and pull requests are welcome.
Please use [Issues](https://github.com/jedaeroweb/cafe/issues), in Korean or English.

If this project is useful to you, a ⭐ helps other small stores and developers find it.

> 버그 제보, 기능 제안, PR 모두 환영합니다. 한국어로 편하게 남겨주세요.
> 도움이 되셨다면 ⭐ Star를 눌러주세요. 다른 분들이 찾는 데 큰 도움이 됩니다.

## 📜 License

[MIT License](license.txt) – completely free to use and modify
> 개인·상업적 사용 모두 완전히 자유롭습니다.

## ✍️ Author

Jedaeroweb

[Jedaeroweb](https://www.jedaeroweb.co.kr)

> Official website of Jedaeroweb.
> 제대로웹


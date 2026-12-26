# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the rails db:seed command (or created alongside the database with db:setup).
#

AuthenticationProvider.create!(name: 'kakao')
AuthenticationProvider.create!(name: 'twitter')
AuthenticationProvider.create!(name: 'google_oauth2')
AuthenticationProvider.create!(name: 'apple')
AuthenticationProvider.create!(name: 'facebook')
AuthenticationProvider.create!(name: 'naver')
AuthenticationProvider.create!(name: 'github')

Payment.create!(:id => 1, :title => '현금결제')
Payment.create!(:id => 2, :title => '카드결제')
Payment.create!(:id => 3, :title => '포인트결제')
Payment.create!(:id => 4, :title => '추후청구')
Payment.create!(:id => 5, :title => '핸드폰결제')
Payment.create!(:id => 6, :title => '계좌이체')
Payment.create!(:id => 7, :title => '가상계좌')
Payment.create!(:id => 8, :title => '무통장입금')


UserType.create!(id: 1, title: '익명사용자만 사용')
UserType.create!(id: 2, title: '회원만 사용')
UserType.create!(id: 3, title: '회원 및 익명사용자')

Company.create!(id: 1, title: '피씨방')
Company.create!(id: 2, title: '매점')
Company.create!(id: 3, title: '임시 매점')

Branch.create!(id: 1, company_id: 1, title: '피씨방', sample: true, branch_setting_attributes: { use_unique_number: true, branch_setting_user_type_attributes: { user_type_id: 1 }, branch_setting_payments_attributes: [{ payment_id: 1 }, { payment_id: 2 }, { payment_id: 3 }, { payment_id: 4 }] })
Branch.create!(id: 2, company_id: 2, title: '매점', branch_setting_attributes: { use_unique_number: true, branch_setting_user_type_attributes: { user_type_id: 2 }, branch_setting_payments_attributes: [{ payment_id: 1 }, { payment_id: 2 }] })
Branch.create!(id: 3, company_id: 3, title: '임시 매점', branch_setting_attributes: { use_unique_number: false, branch_setting_user_type_attributes: { user_type_id: 1 }, branch_setting_payments_attributes: [{ payment_id: 3 }, { payment_id: 4 }] })

Role.create!(id: 1, title: '전체관리자', role: 'super_administrator')
Role.create!(id: 2, title: '관리자', role: 'administrator')
Role.create!(id: 3, title: '보조관리자', role: 'sub_administrator')
Role.create!(id: 4, title: '운영자', role: 'operator')
Role.create!(id: 5, title: '보조운영자', role: 'sub_operator')
Role.create!(id: 6, title: '알바생', role: 'reader')

User.create!(id: 1, branch_id: 1, email: 'user1@jedaeroweb.co.kr', password: 'a12345', password_confirmation: 'a12345', name: '사용자1', phone: '111-1111', registration_date: '2020-11-23')
User.create!(id: 2, branch_id: 1, email: 'user2@jedaeroweb.co.kr', password: 'a12345', password_confirmation: 'a12345', name: '사용자2', phone: '222-2222', registration_date: '2020-11-23')
User.create!(id: 3, branch_id: 1, email: 'user3@jedaeroweb.co.kr', password: 'a12345', password_confirmation: 'a12345', name: '사용자3', phone: '333-3333', registration_date: '2020-11-23')
User.create!(id: 4, branch_id: 1, email: 'user4@jedaeroweb.co.kr', password: 'a12345', password_confirmation: 'a12345', name: '사용자4', phone: '444-4444', registration_date: '2020-11-23')

User.create!(id: 5, branch_id: 2, email: 'user5@jedaeroweb.co.kr', password: 'a12345', password_confirmation: 'a12345', name: '사용자4', phone: '555-5555', registration_date: '2020-11-23')
User.create!(id: 6, branch_id: 2, email: 'user6@jedaeroweb.co.kr', password: 'a12345', password_confirmation: 'a12345', name: '사용자4', phone: '666-6666', registration_date: '2020-11-23')
User.create!(id: 7, branch_id: 2, email: 'user7@jedaeroweb.co.kr', password: 'a12345', password_confirmation: 'a12345', name: '사용자4', phone: '777-7777', registration_date: '2020-11-23')
User.create!(id: 8, branch_id: 2, email: 'user8@jedaeroweb.co.kr', password: 'a12345', password_confirmation: 'a12345', name: '사용자4', phone: '888-8888', registration_date: '2020-11-23')

User.create!(id: 9, branch_id: 3, email: 'user9@jedaeroweb.co.kr', password: 'a12345', password_confirmation: 'a12345', name: '사용자4', phone: '999-9999', registration_date: '2020-11-23')
User.create!(id: 10, branch_id: 3, email: 'user10@jedaeroweb.co.kr', password: 'a12345', password_confirmation: 'a12345', name: '사용자4', phone: '121-1211', registration_date: '2020-11-23')
User.create!(id: 11, branch_id: 3, email: 'user11@jedaeroweb.co.kr', password: 'a12345', password_confirmation: 'a12345', name: '사용자4', phone: '333-4444', registration_date: '2020-11-23')
User.create!(id: 12, branch_id: 3, email: 'user12@jedaeroweb.co.kr', password: 'a12345', password_confirmation: 'a12345', name: '사용자4', phone: '444-5555', registration_date: '2020-11-23')

branch_setting=BranchSetting.find(1)
branch_setting.user_id = 1
branch_setting.save!

#User.create!(id: 13, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '익명사용자')
#User.create!(id: 14, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자1', phone: '111-1111')
#User.create!(id: 15, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자2', phone: '222-2222')
#User.create!(id: 16, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자3', phone: '333-3333')
#User.create!(id: 17, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자4', phone: '444-4444')
#User.create!(id: 18, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자1', phone: '111-2222')
#User.create!(id: 19, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자2', phone: '222-3333')
#User.create!(id: 20, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자3', phone: '333-4444')
#User.create!(id: 21, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자4', phone: '444-5555')
#User.create!(id: 22, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자1', phone: '111-1212')
#User.create!(id: 23, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자2', phone: '222-1313')
#User.create!(id: 24, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자3', phone: '333-1414')
#User.create!(id: 25, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자4', phone: '444-1515')
#User.create!(id: 26, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자1', phone: '111-5555')
#User.create!(id: 27, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자2', phone: '222-6666')
#User.create!(id: 28, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자3', phone: '333-7777')
#User.create!(id: 29, branch_id: 1, email: nil, password: nil, password_confirmation: nil, name: '사용자4', phone: '444-8888')

# UserAdmin 이 있는 회원이 관리자다
UserAdmin.create!(user_id: 1, role_id: 1)

AccountCategory.create!(id: 1, title: '구입', enable: true)
AccountCategory.create!(id: 2, title: '수정', enable: true)
AccountCategory.create!(id: 3, title: '환불', enable: true)
AccountCategory.create!(id: 4, title: '포인트충전', enable: true)
AccountCategory.create!(id: 5, title: '포인트환불', enable: true)

ProductCategory.create!(id: 1, branch_id: 1, title: '커피', enable: true)
ProductCategory.create!(id: 2, branch_id: 1, title: '음료', enable: true)
ProductCategory.create!(id: 3, branch_id: 1, title: '간식', enable: true)

ProductCategory.create!(id: 4, branch_id: 2, title: '커피', enable: true)
ProductCategory.create!(id: 5, branch_id: 2, title: '캔', enable: true)
ProductCategory.create!(id: 6, branch_id: 2, title: '빵', enable: true)

ProductCategory.create!(id: 7, branch_id: 3, title: '음료', enable: true)
ProductCategory.create!(id: 8, branch_id: 3, title: '과자', enable: true)

Product.create!(id: 1, branch_id: 1, product_category_id: 1, title: '아메리카노', price: 2000, enable: true)
Product.create!(id: 2, branch_id: 1, product_category_id: 1, title: '라떼', price: 2000, enable: true)
Product.create!(id: 3, branch_id: 1, product_category_id: 2, title: '우유', price: 2000, enable: true)
Product.create!(id: 4, branch_id: 1, product_category_id: 2, title: '콜라', price: 2000, enable: true)
Product.create!(id: 5, branch_id: 1, product_category_id: 2, title: '사이다', price: 2000, enable: true)
Product.create!(id: 6, branch_id: 1, product_category_id: 3, title: '라면', price: 2000, enable: true)
Product.create!(id: 7, branch_id: 1, product_category_id: 3, title: '빵', price: 2000, enable: true)
Product.create!(id: 8, branch_id: 1, product_category_id: 3, title: '과자', price: 2000, enable: true)
Product.create!(id: 9, branch_id: 2, product_category_id: 4, title: '아메리카노', price: 2000, enable: true)
Product.create!(id: 10, branch_id: 2, product_category_id: 4, title: '라떼', price: 2000, enable: true)
Product.create!(id: 11, branch_id: 2, product_category_id: 5, title: '사이다', price: 2000, enable: true)
Product.create!(id: 12, branch_id: 2, product_category_id: 5, title: '콜라', price: 2000, enable: true)
Product.create!(id: 13, branch_id: 2, product_category_id: 5, title: '주스', price: 2000, enable: true)
Product.create!(id: 14, branch_id: 2, product_category_id: 6, title: '단팥빵', price: 2000, enable: true)
Product.create!(id: 15, branch_id: 2, product_category_id: 6, title: '공갈빵', price: 2000, enable: true)
Product.create!(id: 16, branch_id: 3, product_category_id: 7, title: '콜라', price: 2000, enable: true)
Product.create!(id: 17, branch_id: 3, product_category_id: 8, title: '감자칩', price: 2000, enable: true)

# 상품 사진(webp)과 설명. 같은 이름의 상품은 지점이 달라도 같은 사진과 설명을 쓴다
# 새 사진 출처: Wikimedia Commons (모두 CC0 또는 퍼블릭 도메인)
#   milk: Milk 2.jpg / cola: Glass cola.jpg / juice: Orange juice 1 edit1.jpg / ramen: Cup Noodle Curry.jpg
#   bread: Bread slices.jpg / bread_basket: Bread-breakfast-baguette-sliced (24244220141).jpg / cookie: Cookie stack.jpg
#   red_bean_bread: Anpan 002.jpg / red_bean_bread_pair: Anpan 001.jpg / hollow_bread: 郑店马蹄烧饼 Laoling Zhengdian MatiShaobing.jpg
#   potato_chips: Potato-Chips.jpg / potato_chips_plate: Wavy potato chips.jpg
product_details = {
  '아메리카노' => {
    pictures: %w[ice_coffee],
    content: '<p><strong>진하게 내린 에스프레소에 물과 얼음을 더한 깔끔한 커피</strong></p><p>고소한 향과 쌉싸름한 끝맛이 어우러져 언제 마셔도 부담이 없습니다.</p><ul><li>단맛 없이 산뜻한 맛</li><li>빵이나 과자와 잘 어울립니다</li><li>카페인이 들어 있습니다</li></ul>'
  },
  '라떼' => {
    pictures: %w[latte],
    content: '<p><strong>에스프레소에 우유를 듬뿍 넣은 부드러운 커피</strong></p><p>진한 커피와 고소한 우유가 층을 이룹니다. 잘 저어서 드세요.</p><ul><li>쓴맛이 적고 부드러운 맛</li><li>우유와 카페인이 들어 있습니다</li></ul>'
  },
  '우유' => {
    pictures: %w[milk],
    content: '<p><strong>차갑게 보관한 고소하고 신선한 우유</strong></p><p>그냥 마셔도 좋고 빵이나 과자에 곁들이면 더 맛있습니다.</p><ul><li>카페인이 없어 누구나 편하게</li><li>우유 알레르기가 있다면 주의하세요</li></ul>'
  },
  '콜라' => {
    pictures: %w[cola],
    content: '<p><strong>톡 쏘는 탄산과 달콤한 맛의 시원한 콜라</strong></p><p>얼음을 넣어 차갑게 마시면 가장 맛있습니다.</p><ul><li>라면, 감자칩과 잘 어울립니다</li><li>카페인이 들어 있습니다</li></ul>'
  },
  '사이다' => {
    pictures: %w[cider],
    content: '<p><strong>맑고 청량한 레몬라임 향 탄산음료</strong></p><p>깔끔한 단맛과 시원한 탄산이 입안을 개운하게 해 줍니다.</p><ul><li>기름진 간식과 잘 어울립니다</li><li>차갑게 드시는 것을 추천합니다</li></ul>'
  },
  '라면' => {
    pictures: %w[ramen],
    content: '<p><strong>출출할 때 생각나는 따끈하고 얼큰한 라면</strong></p><p>꼬들꼬들한 면발과 진한 국물로 든든하게 한 끼를 채워 보세요.</p><ul><li>주문 후 바로 조리합니다</li><li>뜨거우니 조심해서 드세요</li><li>밀이 들어 있습니다</li></ul>'
  },
  '빵' => {
    pictures: %w[bread bread_basket],
    content: '<p><strong>겉은 고소하고 속은 촉촉한 담백한 빵</strong></p><p>자극적이지 않아 커피나 우유와 함께 가볍게 먹기 좋습니다.</p><ul><li>간단한 아침 식사나 간식으로</li><li>밀이 들어 있습니다</li></ul>'
  },
  '과자' => {
    pictures: %w[cookie],
    content: '<p><strong>바삭하고 달콤한 쿠키</strong></p><p>한입 베어 물면 고소한 버터 향과 초콜릿의 단맛이 퍼집니다.</p><ul><li>아메리카노, 우유와 잘 어울립니다</li><li>밀과 우유가 들어 있습니다</li></ul>'
  },
  '주스' => {
    pictures: %w[juice],
    content: '<p><strong>상큼한 오렌지 주스</strong></p><p>새콤달콤한 오렌지의 맛과 향을 시원하게 즐겨 보세요.</p><ul><li>카페인과 탄산이 없습니다</li><li>마시기 전에 가볍게 흔들어 주세요</li></ul>'
  },
  '단팥빵' => {
    pictures: %w[red_bean_bread red_bean_bread_pair],
    content: '<p><strong>달콤한 팥소를 가득 채운 추억의 단팥빵</strong></p><p>폭신한 빵 속에 진한 팥소가 들어 있어 하나만 먹어도 든든합니다.</p><ul><li>차가운 우유와 특히 잘 어울립니다</li><li>밀이 들어 있습니다</li></ul>'
  },
  '공갈빵' => {
    pictures: %w[hollow_bread],
    content: '<p><strong>속이 텅 비어 더 재미있는 바삭한 공갈빵</strong></p><p>크게 부푼 얇은 껍질을 깨면 안쪽에 달콤한 설탕 시럽이 얇게 발려 있습니다.</p><ul><li>손으로 부숴 나눠 먹기 좋습니다</li><li>밀이 들어 있습니다</li></ul>'
  },
  '감자칩' => {
    pictures: %w[potato_chips potato_chips_plate],
    content: '<p><strong>얇게 썬 감자를 바삭하게 튀긴 짭짤한 감자칩</strong></p><p>한번 손대면 멈추기 어려운 고소한 맛입니다.</p><ul><li>콜라, 사이다와 잘 어울립니다</li><li>개봉 후에는 빨리 드세요</li></ul>'
  }
}

Product.find_each do |product|
  details = product_details.fetch(product.title)
  product.update!(content: details[:content])

  details[:pictures].each do |name|
    File.open(Rails.root.join('app', 'assets', 'images', "#{name}.webp")) do |file|
      ProductPicture.create!(product_id: product.id, picture: file)
    end
  end
end

Group.create!(id: 1, branch_id: 1, title: 'VIP')
Group.create!(id: 2, branch_id: 1, title: 'Special')
Group.create!(id: 3, branch_id: 1, title: 'Normal')

I18n.locale = :en

role = Role.find(1)
role.title = 'super administrator'
role.save!

role = Role.find(2)
role.title = 'administrator'
role.save!

role = Role.find(3)
role.title = 'sub administrator'
role.save!

#role = Role.find(4)
#role.title = 'operator'
#role.save!

#role = Role.find(5)
#role.title = 'sub operator'
#role.save!

#role = Role.find(6)
#role.title = 'reader'
#role.save!

payment = Payment.find(1)
payment.title = 'cash'
payment.save!

payment = Payment.find(2)
payment.title = 'card'
payment.save!

payment = Payment.find(3)
payment.title = 'point'
payment.save!

payment = Payment.find(4)
payment.title = 'admin'
payment.save!

payment = Payment.find(5)
payment.title = 'cellphone'
payment.save!

payment = Payment.find(6)
payment.title = 'account transaction'
payment.save!

payment = Payment.find(7)
payment.title = 'admin'
payment.save!

payment = Payment.find(8)
payment.title = 'admin'
payment.save!

user_type = UserType.find(1)
user_type.title = 'use members only'
user_type.save!

user_type = UserType.find(2)
user_type.title = 'not use members / only anon'
user_type.save!

user_type = UserType.find(3)
user_type.title = 'use members and anon'
user_type.save!

account_category = AccountCategory.find(1)
account_category.title = 'buy'
account_category.save!

account_category = AccountCategory.find(2)
account_category.title = 'refund'
account_category.save!

account_category = AccountCategory.find(3)
account_category.title = 'charge_point'
account_category.save!

account_category = AccountCategory.find(4)
account_category.title = 'refund point'
account_category.save!


product_category = ProductCategory.find(1)
product_category.title = 'coffee'
product_category.save!

product_category = ProductCategory.find(2)
product_category.title = 'beverage'
product_category.save!

product_category = ProductCategory.find(3)
product_category.title = 'snack'
product_category.save!

product = Product.find(1)
product.title = 'coffee'
product.save!

product = Product.find(2)
product.title = 'latte'
product.save!

product = Product.find(3)
product.title = 'milk'
product.save!

product = Product.find(4)
product.title = 'coke'
product.save!

product = Product.find(5)
product.title = 'cider'
product.save!

product = Product.find(6)
product.title = 'ramen(noodle)'
product.save!

product = Product.find(7)
product.title = 'bread'
product.save!


I18n.locale = :'zh-CN'

payment = Payment.find(1)
payment.title = 'cash'
payment.save!

payment = Payment.find(2)
payment.title = 'card'
payment.save!

payment = Payment.find(3)
payment.title = 'point'
payment.save!

payment = Payment.find(4)
payment.title = 'admin'
payment.save!

payment = Payment.find(5)
payment.title = 'admin'
payment.save!

payment = Payment.find(6)
payment.title = 'admin'
payment.save!

payment = Payment.find(7)
payment.title = 'admin'
payment.save!

payment = Payment.find(8)
payment.title = 'admin'
payment.save!

user_type = UserType.find(1)
user_type.title = 'use members only'
user_type.save!

user_type = UserType.find(2)
user_type.title = 'not use members / only anon'
user_type.save!

user_type = UserType.find(3)
user_type.title = 'use members and anon'
user_type.save!

account_category = AccountCategory.find(1)
account_category.title = 'buy'
account_category.save!

account_category = AccountCategory.find(2)
account_category.title = 'refund'
account_category.save!

account_category = AccountCategory.find(3)
account_category.title = 'charge_point'
account_category.save!

account_category = AccountCategory.find(4)
account_category.title = 'refund point'
account_category.save!

role = Role.find(1)
role.title = 'super administrator'
role.save!

role = Role.find(2)
role.title = 'administrator'
role.save!

role = Role.find(3)
role.title = 'sub administrator'
role.save!

role = Role.find(4)
role.title = 'operator'
role.save!

role = Role.find(5)
role.title = 'sub operator'
role.save!

role = Role.find(6)
role.title = 'reader'
role.save!

product_category = ProductCategory.find(1)
product_category.title = '咖啡'
product_category.save!

product_category = ProductCategory.find(2)
product_category.title = '饮料'
product_category.save!

product_category = ProductCategory.find(3)
product_category.title = '小吃'
product_category.save!

product = Product.find(1)
product.title = '美式咖啡'
product.save!

product = Product.find(2)
product.title = '拿铁'
product.save!

product = Product.find(3)
product.title = '牛奶'
product.save!

product = Product.find(4)
product.title = '可乐'
product.save!

product = Product.find(5)
product.title = '雪碧'
product.save!

product = Product.find(6)
product.title = '拉面'
product.save!

product = Product.find(7)
product.title = '面包'
product.save!



I18n.locale = :ja

role = Role.find(1)
role.title = 'super administrator'
role.save!

role = Role.find(2)
role.title = 'administrator'
role.save!

role = Role.find(3)
role.title = 'sub administrator'
role.save!

role = Role.find(4)
role.title = 'operator'
role.save!

role = Role.find(5)
role.title = 'sub operator'
role.save!

role = Role.find(6)
role.title = 'reader'
role.save!

payment = Payment.find(1)
payment.title = 'cash'
payment.save!

payment = Payment.find(2)
payment.title = 'card'
payment.save!

payment = Payment.find(3)
payment.title = 'point'
payment.save!

payment = Payment.find(4)
payment.title = 'admin'
payment.save!

payment = Payment.find(5)
payment.title = 'cellphone'
payment.save!

payment = Payment.find(6)
payment.title = 'account transaction'
payment.save!

payment = Payment.find(7)
payment.title = 'admin'
payment.save!

payment = Payment.find(8)
payment.title = 'admin'
payment.save!

user_type = UserType.find(1)
user_type.title = 'use members only'
user_type.save!

user_type = UserType.find(2)
user_type.title = 'not use members / only anon'
user_type.save!

user_type = UserType.find(3)
user_type.title = 'use members and anon'
user_type.save!

account_category = AccountCategory.find(1)
account_category.title = 'buy'
account_category.save!

account_category = AccountCategory.find(2)
account_category.title = 'refund'
account_category.save!

account_category = AccountCategory.find(3)
account_category.title = 'charge_point'
account_category.save!

account_category = AccountCategory.find(4)
account_category.title = 'refund point'
account_category.save!


product_category = ProductCategory.find(1)
product_category.title = 'コーヒー'
product_category.save!

product_category = ProductCategory.find(2)
product_category.title = '飲み物'
product_category.save!

product_category = ProductCategory.find(3)
product_category.title = 'スナック'
product_category.save!

product = Product.find(1)
product.title = 'コーヒー'
product.save!

product = Product.find(2)
product.title = 'カフェーオレ'
product.save!

product = Product.find(3)
product.title = '牛乳'
product.save!

product = Product.find(4)
product.title = 'coke'
product.save!

product = Product.find(5)
product.title = 'cider'
product.save!

product = Product.find(6)
product.title = '拉麺'
product.save!

product = Product.find(7)
product.title = 'パン'
product.save!
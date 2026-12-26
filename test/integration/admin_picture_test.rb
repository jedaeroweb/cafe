require "test_helper"

class AdminPictureTest < ActionDispatch::IntegrationTest
  UPLOADERS = [UserPictureUploader].freeze

  setup do
    Payment.create!(id: 1, title: "현금결제")
    UserType.create!(id: 1, title: "익명사용자만 사용")
    Role.create!(id: 1, title: "전체관리자", role: "super_administrator")
    branch = Branch.create!(company: Company.create!(title: "회사"), title: "본점", branch_setting_attributes: {
      use_unique_number: true, branch_setting_user_type_attributes: { user_type_id: 1 }, branch_setting_payments_attributes: [{ payment_id: 1 }]
    })
    @user = User.create!(email: "owner@example.com", branch: branch, name: "주인", password: "a12345")
    UserAdmin.create!(user: @user, role_id: 1)
    post user_session_path, params: { user: { email: @user.email, password: "a12345" } }

    # 개발용 사진과 섞이지 않게 한다
    @roots = UPLOADERS.map(&:root)
    @upload_dir = Dir.mktmpdir
    UPLOADERS.each { |uploader| uploader.root = @upload_dir }
  end

  teardown do
    UPLOADERS.zip(@roots) { |uploader, root| uploader.root = root }
    FileUtils.remove_entry(@upload_dir)
  end

  %i[admin user].each do |name|
    test "adds, replaces and removes the picture on the #{name} screen" do
      model = UserPicture
      path = public_send(:"admin_#{name}_path", @user)
      edit_path = public_send(:"edit_admin_#{name}_path", @user)
      save = ->(picture) { patch path, params: { user: { name: @user.name, user_picture_attributes: picture } } }

      get edit_path
      assert_select "form[enctype='multipart/form-data'] input[type=file]", 1
      assert_select ".picture-list", 0

      save.({ picture: image("btn_google.png"), _destroy: "0" })
      assert_redirected_to path
      follow_redirect!
      assert_select "img.detail__picture[src*='btn_google']", 1
      get edit_path
      assert_select ".edit-form__profile img", 1
      assert_select ".picture-list img", 1

      # 새 사진을 함께 올렸으면 삭제보다 앞선다
      save.({ picture: image("flag_gb.png"), _destroy: "1" })
      assert_equal ["flag_gb.png"], model.all.map { |picture| picture.picture.file.filename }

      save.({ picture: "", _destroy: "0" })
      assert_equal 1, model.count

      save.({ picture: text_file })
      assert_response :unprocessable_content
      assert_select ".alert-danger li", /사진.*jpg, jpeg, gif, png/
      assert_equal "flag_gb.png", model.first.picture.file.filename

      save.({ picture: "", _destroy: "1" })
      assert_equal 0, model.count
      get path
      assert_select ".detail__picture--empty", 1
    end
  end

  private

  def image(filename)
    source = Rails.root.join("app/assets/images/btn_google.png")
    copy = File.join(@upload_dir, filename)
    FileUtils.cp(source, copy)
    Rack::Test::UploadedFile.new(copy, "image/png")
  end

  def text_file
    path = File.join(@upload_dir, "page.html")
    File.write(path, "<script>alert(1)</script>")
    Rack::Test::UploadedFile.new(path, "image/png")
  end
end

require_relative "../test_helper"
require "action_dispatch/testing/integration"

class PostsI18nTest < ActionDispatch::IntegrationTest
  setup do
    LeanCms::Session.delete_all
    LeanCms::Post.delete_all
    User.delete_all
    @user = User.create!(email_address: "admin@example.com", password: "secret123", active: true, is_super_admin: true)
    post "/lean-cms/login", params: { email_address: "admin@example.com", password: "secret123" }
  end

  test "index renders in English by default" do
    create_post
    get "/lean-cms/posts"

    assert_response :success
    assert_includes response.body, "Manage your blog posts and portfolio items"
    assert_includes response.body, "Published"
    assert_includes response.body, "Sep 07, 2026"
    refute_includes response.body, "translation missing"
  end

  test "index renders in pt-BR" do
    create_post
    I18n.with_locale(:"pt-BR") { get "/lean-cms/posts" }

    assert_response :success
    assert_includes response.body, "Gerencie seus posts de blog e itens de portfólio"
    assert_includes response.body, "Publicado"
    assert_includes response.body, "07/09/2026"
    assert_includes response.body, "Tem certeza de que deseja excluir este post?"
    refute_includes response.body, "translation missing"
  end

  test "empty index renders in pt-BR" do
    I18n.with_locale(:"pt-BR") { get "/lean-cms/posts" }

    assert_includes response.body, "Nenhum post ainda"
    refute_includes response.body, "translation missing"
  end

  test "new form renders in pt-BR with translated status options" do
    I18n.with_locale(:"pt-BR") { get "/lean-cms/posts/new" }

    assert_response :success
    assert_includes response.body, "Criar novo post"
    assert_includes response.body, "Título"
    assert_includes response.body, ">Rascunho</option>"
    assert_includes response.body, ">Publicado</option>"
    refute_includes response.body, "translation missing"
  end

  test "validation errors render in pt-BR" do
    I18n.with_locale(:"pt-BR") do
      post "/lean-cms/posts", params: { lean_cms_post: { title: "", slug: "", status: "draft" } }
    end

    assert_response :unprocessable_entity
    assert_includes response.body, "2 erros impediram que este post fosse salvo:"
    assert_includes response.body, "Título não pode ficar em branco"
    refute_includes response.body, "Translation missing"
  end

  test "flash after create renders in pt-BR" do
    I18n.with_locale(:"pt-BR") do
      post "/lean-cms/posts", params: { lean_cms_post: { title: "Olá", slug: "ola", status: "draft", content_type: "blog" } }
      follow_redirect!
    end

    assert_includes response.body, "Post criado com sucesso."
  end

  private

  def create_post
    LeanCms::Post.create!(title: "Hello", slug: "hello", status: :published, content_type: :blog,
                          published_at: Time.zone.local(2026, 9, 7, 15, 30), author: @user, last_edited_by: @user)
  end
end

class PostsController < ApplicationController
  before_action :set_post, only: [:show, :edit, :update, :destroy]

  # GET /posts
  # GET /posts.json
  def index
    @posts = @q.result(distinct: true)
               .includes(:user, comments: :user)
               .order(updated_at: :desc)
               .paginate(page: params[:page], per_page: 5)
  end

  # GET /posts/catalog
  # GET /posts/catalog.json
  def catalog
    @posts = @q.result(distinct: true)
               .includes(:user)
               .order(updated_at: :desc)
               .paginate(page: params[:page], per_page: 30)
  end

  # GET /posts/1
  # GET /posts/1.json
  def show
  end

  # GET /posts/new
  def new
    @post = Post.new
    @post.comments.build
    render :new_modal, layout: false if request.xhr?
  end

  # GET /posts/1/edit
  def edit
  end

  # POST /posts
  # POST /posts.json
  def create
    @post = current_or_guest_user.posts.new(post_params)
    @post.comments.each { |comment| comment.user = current_or_guest_user }

    respond_to do |format|
      if @post.save
        format.html { redirect_to posts_path, notice: 'Post was successfully created.' }
        format.json { render :show, status: :created, location: @post }
        format.js
      else
        @post.comments.build if @post.comments.empty?
        format.html { render :new }
        format.json { render json: @post.errors, status: :unprocessable_entity }
        format.js { render :create_failure }
      end
    end
  end

  # PATCH/PUT /posts/1
  # PATCH/PUT /posts/1.json
  def update
    respond_to do |format|
      if @post.update(post_params)
        format.html { redirect_to posts_path, notice: 'Post was successfully updated.' }
        format.json { render :show, status: :ok, location: @post }
      else
        format.html { render :edit }
        format.json { render json: @post.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /posts/1
  # DELETE /posts/1.json
  def destroy
    @post.destroy
    respond_to do |format|
      format.html { redirect_to posts_path, notice: 'Post was successfully deleted.' }
      format.json { head :no_content }
    end
  end
  
  def _run_logging_in_user_callbacks
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_post
      @post = if action_name == "show"
        Post.includes(:user, comments: :user).find(params[:id])
      else
        Post.find(params[:id])
      end
    end

    # Never trust parameters from the scary internet, only allow the white list through.
    def post_params
      params.require(:post).permit(:user_id, :image, :title, comments_attributes: [:content])
    end
end

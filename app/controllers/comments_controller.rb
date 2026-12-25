class CommentsController < ApplicationController
  before_action :set_post, only: [:new]
  before_action :set_comment, only: [:show, :edit, :update, :destroy]

  # GET /comments
  # GET /comments.json
  def index
    @comments = Comment.all
  end

  # GET /comments/1
  # GET /comments/1.json
  def show
  end

  # GET /comments/new
  def new
    @comment = Comment.new(post_id: params[:post_id], content: params[:content])
    render :new_modal, layout: false if request.xhr?
  end

  # GET /comments/1/edit
  def edit
    @post = @comment.post
    render :edit_modal, layout: false if request.xhr?
  end

  # POST /comments
  # POST /comments.json
  def create
    @comment = current_or_guest_user.comments.new(comment_params)

    respond_to do |format|
      if @comment.save
        @comment.post.touch
        format.html { redirect_back fallback_location: post_path(@comment.post), notice: 'Comment was successfully created.' }
        format.json { render :show, status: :created, location: @comment }
        format.js
      else
        @post = Post.find_by(id: @comment.post_id)
        format.html { render :new }
        format.json { render json: @comment.errors, status: :unprocessable_entity }
        format.js { render :create_failure }
      end
    end
  end

  # PATCH/PUT /comments/1
  # PATCH/PUT /comments/1.json
  def update
    respond_to do |format|
      if @comment.update(comment_params)
        format.html { redirect_back fallback_location: post_path(@comment.post), notice: 'Comment was successfully updated.' }
        format.json { render :show, status: :ok, location: @comment }
        format.js
      else
        @post = @comment.post
        format.html { render :edit }
        format.json { render json: @comment.errors, status: :unprocessable_entity }
        format.js { render :update_failure }
      end
    end
  end

  # DELETE /comments/1
  # DELETE /comments/1.json
  def destroy
    @comment.destroy
    respond_to do |format|
      format.html { redirect_back fallback_location: post_path(@comment.post), notice: 'Comment was successfully deleted.' }
      format.json { head :no_content }
    end
  end

  private
    def set_post
      @post = Post.find(params[:post_id])
    end

    # Use callbacks to share common setup or constraints between actions.
    def set_comment
      @comment = Comment.find(params[:id])
    end

    # Never trust parameters from the scary internet, only allow the white list through.
    def comment_params
      params.require(:comment).permit(:content, :image, :user_id, :post_id)
    end
end

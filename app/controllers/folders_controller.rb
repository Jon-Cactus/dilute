class FoldersController < ApplicationController
  def create
    @folder = Folder.new(folder_params)
    @folder.user = current_user
    if @folder.save
      redirect_to perfumes_path(folder_id: @folder.id)
    else
      redirect_to perfumes_path, alert: @folder.errors.full_messages.to_sentence
    end
  end

  def update
    @folder = current_user.folders.find(params[:id])
    if @folder.update(folder_params)
      redirect_to perfumes_path(folder_id: @folder.id)
    else
      redirect_to perfumes_path(folder_id: @folder.id), alert: @folder.errors.full_messages.to_sentence
    end
  end

  def destroy
    @folder = current_user.folders.find(params[:id])
    @folder.destroy
    redirect_to perfumes_path, notice: "#{@folder.name} was deleted. Its perfumes are still here.", status: :see_other
  end

  private

  def folder_params
    params.require(:folder).permit(:name)
  end
end

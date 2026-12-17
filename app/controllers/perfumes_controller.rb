class PerfumesController < ApplicationController
  def index
    @folders = current_user.folders.includes(:perfumes).order(:name)
    @perfumes = current_user.perfumes.includes(:folder, versions: :formula_items).order(updated_at: :desc)

    if params[:folder_id] == "none"
      @perfumes = @perfumes.where(folder: nil)
    elsif params[:folder_id].present?
      @folder = current_user.folders.find(params[:folder_id])
      @perfumes = @perfumes.where(folder: @folder)
    end
  end

  # The formula is on the page of each version
  def show
    @perfume = current_user.perfumes.find(params[:id])
    redirect_to version_path(@perfume.latest_version)
  end

  def create
    @perfume = Perfume.new(name: "Untitled perfume")
    @perfume.user = current_user
    @perfume.folder = current_user.folders.find(params[:folder_id]) if params[:folder_id].present?
    @perfume.save
    redirect_to perfume_path(@perfume)
  end

  # JSON is for the fields that save themselves, HTML is for the folder select in the index
  def update
    @perfume = current_user.perfumes.find(params[:id])
    if @perfume.update(perfume_params)
      respond_to do |format|
        format.json { render json: @perfume }
        format.html { redirect_back_or_to perfumes_path }
      end
    else
      respond_to do |format|
        format.json { render json: { errors: @perfume.errors.full_messages }, status: :unprocessable_content }
        format.html { redirect_back_or_to perfumes_path, alert: @perfume.errors.full_messages.to_sentence }
      end
    end
  end

  def destroy
    @perfume = current_user.perfumes.find(params[:id])
    @perfume.destroy
    redirect_to perfumes_path, notice: "#{@perfume.name} was deleted.", status: :see_other
  end

  private

  def perfume_params
    params.require(:perfume).permit(:name, :folder_id)
  end
end

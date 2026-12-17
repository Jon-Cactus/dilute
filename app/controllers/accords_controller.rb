class AccordsController < ApplicationController
  def index
    @accords = current_user.accords
                           .includes(versions: { formula_items: :ingredient, accord_uses: { version: :perfume } })
                           .order(updated_at: :desc)
  end

  # The formula is on the page of each version
  def show
    @accord = current_user.accords.find(params[:id])
    redirect_to version_path(@accord.latest_version)
  end

  def create
    @accord = Accord.new(name: "Untitled accord")
    @accord.user = current_user
    @accord.save
    redirect_to accord_path(@accord)
  end

  def update
    @accord = current_user.accords.find(params[:id])
    if @accord.update(accord_params)
      respond_to do |format|
        format.json { render json: @accord }
        format.html { redirect_to accord_path(@accord) }
      end
    else
      respond_to do |format|
        format.json { render json: { errors: @accord.errors.full_messages }, status: :unprocessable_content }
        format.html { redirect_to accord_path(@accord), alert: @accord.errors.full_messages.to_sentence }
      end
    end
  end

  def destroy
    @accord = current_user.accords.find(params[:id])
    if @accord.perfumes.any?
      names = @accord.perfumes.map(&:name).to_sentence
      redirect_to accord_path(@accord), alert: "#{@accord.name} is used in #{names}.", status: :see_other
    else
      @accord.destroy
      redirect_to accords_path, notice: "#{@accord.name} was deleted.", status: :see_other
    end
  end

  private

  def accord_params
    params.require(:accord).permit(:name)
  end
end

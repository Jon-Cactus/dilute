class VersionsController < ApplicationController
  def show
    @version = current_user.versions.with_formula.find(params[:id])
    @folders = current_user.folders.order(:name)
    # The suggestions for the ingredient fields
    ingredients = Ingredient.catalogue + current_user.ingredients
    @ingredient_names = ingredients.map(&:name).uniq.sort
  end

  def update
    @version = current_user.versions.find(params[:id])
    if @version.update(version_params)
      respond_to do |format|
        format.json { render json: @version }
        format.html { redirect_to version_path(@version) }
      end
    else
      respond_to do |format|
        format.json { render json: { errors: @version.errors.full_messages }, status: :unprocessable_content }
        format.html { redirect_to version_path(@version), alert: @version.errors.full_messages.to_sentence }
      end
    end
  end

  def destroy
    @version = current_user.versions.find(params[:id])
    parent = @version.parent
    if parent.versions.count == 1
      redirect_to version_path(@version), alert: "You can't delete the only version.", status: :see_other
    elsif @version.used_in.any?
      names = @version.used_in.map(&:full_name).to_sentence
      redirect_to version_path(@version), alert: "#{@version.name} is used in #{names}.", status: :see_other
    else
      @version.destroy
      redirect_to parent, notice: "#{@version.name} was deleted.", status: :see_other
    end
  end

  def copy
    @version = current_user.versions.find(params[:id])
    redirect_to version_path(@version.copy)
  end

  # The card that appears when you hover over an accord in a perfume
  def summary
    @version = current_user.versions.with_formula.find(params[:id])
    render partial: "versions/summary", locals: { version: @version }
  end

  private

  def version_params
    params.require(:version).permit(:name, :formulated_on, :description, :notes, :result)
  end
end

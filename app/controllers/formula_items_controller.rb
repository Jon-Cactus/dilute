# These actions are called from the sheet, see app/javascript/controllers/formula_controller.js
class FormulaItemsController < ApplicationController
  # Adds an empty row to the page with create.turbo_stream.erb
  def create
    @version = current_user.versions.find(params[:version_id])
    last_item = @version.items_in(params[:section]).last
    @formula_item = FormulaItem.new(section: params[:section])
    @formula_item.version = @version
    @formula_item.position = last_item ? last_item.position + 1 : 0
    if @formula_item.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to version_path(@version) }
      end
    else
      redirect_to version_path(@version), alert: @formula_item.errors.full_messages.to_sentence
    end
  end

  def update
    @formula_item = FormulaItem.find(params[:id])
    # This raises a 404 if the version isn't one of the current user's
    version = current_user.versions.find(@formula_item.version_id)
    if @formula_item.update(formula_item_params)
      render_results(version)
    else
      render json: { errors: @formula_item.errors.full_messages }, status: :unprocessable_content
    end
  end

  def destroy
    @formula_item = FormulaItem.find(params[:id])
    version = current_user.versions.find(@formula_item.version_id)
    @formula_item.destroy
    render_results(version)
  end

  # Receives the ids of all the rows of a section, in their new order
  def sort
    version = current_user.versions.find(params[:version_id])
    params[:ids].each_with_index do |id, index|
      version.formula_items.find(id).update(section: params[:section], position: index)
    end
    render_results(version)
  end

  private

  # One change can modify the percentages of every row, so we send all the results again
  def render_results(version)
    @version = Version.with_formula.find(version.id)
    render "versions/results", formats: :json
  end

  def formula_item_params
    params.require(:formula_item)
          .permit(:ingredient_name, :accord_version_id, :dilution, :alcohol, :weight, :mixed, :comment)
  end
end

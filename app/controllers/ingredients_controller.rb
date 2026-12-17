class IngredientsController < ApplicationController
  def index
    @my_ingredients = current_user.ingredients.order(:name)
    @catalogue = Ingredient.catalogue.order(:name)
  end

  def new
    @ingredient = Ingredient.new
  end

  def create
    @ingredient = Ingredient.new(ingredient_params)
    @ingredient.user = current_user
    if @ingredient.save
      redirect_to ingredients_path, notice: "#{@ingredient.name} was added."
    else
      render "new", status: :unprocessable_content
    end
  end

  # Users can only change their own ingredients, not the ones in the catalogue
  def edit
    @ingredient = current_user.ingredients.find(params[:id])
  end

  def update
    @ingredient = current_user.ingredients.find(params[:id])
    if @ingredient.update(ingredient_params)
      redirect_to ingredients_path, notice: "#{@ingredient.name} was updated."
    else
      render "edit", status: :unprocessable_content
    end
  end

  def destroy
    @ingredient = current_user.ingredients.find(params[:id])
    if @ingredient.destroy
      redirect_to ingredients_path, notice: "#{@ingredient.name} was deleted.", status: :see_other
    else
      redirect_to ingredients_path, alert: "#{@ingredient.name} is used in a formula.", status: :see_other
    end
  end

  private

  def ingredient_params
    params.require(:ingredient).permit(:name, :default_dilution, :ifra_limit, :ifra_note)
  end
end

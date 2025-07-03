class Admin::QuoteItemsController < Admin::BaseController
  before_action :set_quote
  before_action :set_quote_item, only: [ :update ]

  def update
    if @quote_item.update(quote_item_params)
      flash[:notice] = "Cotización actualizada exitosamente."
    else
      flash[:alert] = "No se pudo actualizar la cotización."
    end
    redirect_to edit_admin_quote_path(@quote)
  end

  private

  def set_quote
    @quote = Quote.find(params[:quote_id])
  end

  def set_quote_item
    @quote_item = @quote.quote_items.find(params[:id])
  end

  def quote_item_params
    params.require(:quote_item).permit(:quantity, :price)
  end
end

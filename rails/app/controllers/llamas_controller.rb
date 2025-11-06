class LlamasController < ApplicationController
  before_action :set_llama, only: %i[ show edit update destroy feed play sleep clean ]
  before_action :authenticate_user!, except: [:index, :show]

  # GET /llamas or /llamas.json
  def index
    @llamas = Llama.all
  end

  # GET /llamas/1 or /llamas/1.json
  def show
    @llama.apply_stat_decay!
    
    respond_to do |format|
      format.html
      format.json { render json: { hunger: @llama.hunger, happiness: @llama.happiness, energy: @llama.energy, cleanliness: @llama.cleanliness } }
    end
  end

  # GET /llamas/new
  def new
    @llama = Llama.new
  end

  # GET /llamas/1/edit
  def edit
  end

  # POST /llamas or /llamas.json
  def create
    @llama = Llama.new(llama_params)

    respond_to do |format|
      if @llama.save
        format.html { redirect_to @llama, notice: "Llama was successfully created." }
        format.json { render :show, status: :created, location: @llama }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @llama.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /llamas/1 or /llamas/1.json
  def update
    respond_to do |format|
      if @llama.update(llama_params)
        format.html { redirect_to @llama, notice: "Llama was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @llama }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @llama.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /llamas/1 or /llamas/1.json
  def destroy
    @llama.destroy!

    respond_to do |format|
      format.html { redirect_to llamas_path, notice: "Llama was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  # POST /llamas/1/feed
  def feed
    @llama.update(hunger: [@llama.hunger - 30, 0].max, happiness: [@llama.happiness + 10, 100].min, last_action_at: Time.current)
    Activity.create!(user_id: @llama.user_id, llama_id: @llama.id, action: 'feed')
    
    render json: { hunger: @llama.hunger, happiness: @llama.happiness, energy: @llama.energy, cleanliness: @llama.cleanliness, message: "Fed #{@llama.name}!" }
  end

  # POST /llamas/1/play
  def play
    @llama.update(happiness: [@llama.happiness + 25, 100].min, energy: [@llama.energy - 15, 0].max, hunger: [@llama.hunger + 10, 100].min, last_action_at: Time.current)
    Activity.create!(user_id: @llama.user_id, llama_id: @llama.id, action: 'play')
    
    render json: { hunger: @llama.hunger, happiness: @llama.happiness, energy: @llama.energy, cleanliness: @llama.cleanliness, message: "Played with #{@llama.name}!" }
  end

  # POST /llamas/1/sleep
  def sleep
    @llama.update(energy: [@llama.energy + 40, 100].min, hunger: [@llama.hunger + 5, 100].min, cleanliness: [@llama.cleanliness - 5, 0].max, last_action_at: Time.current)
    Activity.create!(user_id: @llama.user_id, llama_id: @llama.id, action: 'sleep')
    
    render json: { hunger: @llama.hunger, happiness: @llama.happiness, energy: @llama.energy, cleanliness: @llama.cleanliness, message: "#{@llama.name} took a nap!" }
  end

  # POST /llamas/1/clean
  def clean
    @llama.update(cleanliness: [@llama.cleanliness + 35, 100].min, happiness: [@llama.happiness + 5, 100].min, energy: [@llama.energy - 10, 0].max, last_action_at: Time.current)
    Activity.create!(user_id: @llama.user_id, llama_id: @llama.id, action: 'clean')
    
    render json: { hunger: @llama.hunger, happiness: @llama.happiness, energy: @llama.energy, cleanliness: @llama.cleanliness, message: "Cleaned #{@llama.name}!" }
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_llama
      @llama = Llama.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def llama_params
      params.require(:llama).permit(:user_id, :name, :hunger, :happiness, :energy, :cleanliness, :is_alive, :last_action_at)
    end
end

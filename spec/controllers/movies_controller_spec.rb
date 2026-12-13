require 'rails_helper'

describe MoviesController, type: :controller do
  describe 'searching TMDb' do
    before :each do
      @fake_results = [double('movie1'), double('movie2')]
    end

    it 'calls the model method that performs TMDb search' do
      expect(Movie).to receive(:find_in_tmdb).with({ title: 'Manhunter' }).and_return(@fake_results)
      get :search_tmdb, params: { title: 'Manhunter' }
    end

    it 'forwards the year and language when supplied' do
      terms = { title: 'Manhunter', release_year: '1986', language: 'en' }
      expect(Movie).to receive(:find_in_tmdb).with(terms).and_return(@fake_results)
      get :search_tmdb, params: terms
    end

    it 'opens the form without searching or showing a warning' do
      expect(Movie).not_to receive(:find_in_tmdb)
      get :search_tmdb
      expect(flash[:alert]).to be_nil
    end

    it 'rejects a blank title before searching' do
      expect(Movie).not_to receive(:find_in_tmdb)
      get :search_tmdb, params: { title: ' ', language: 'all' }
      expect(flash[:alert]).to eq('Please fill in all required fields!')
    end

    it 'warns when nothing matches' do
      allow(Movie).to receive(:find_in_tmdb).and_return([])
      get :search_tmdb, params: { title: 'Unknown' }
      expect(flash[:alert]).to eq('No movies found with given parameters!')
    end

    describe 'after valid search' do
      before :each do
        allow(Movie).to receive(:find_in_tmdb).and_return(@fake_results)
        get :search_tmdb, params: { title: 'Manhunter' }
      end

      it 'selects the Search Results template for rendering' do
        expect(response).to render_template('search_tmdb')
      end

      it 'makes the TMDb search results available to that template' do
        expect(assigns(:movies)).to eq(@fake_results)
      end
    end
  end

  describe 'adding a TMDb result' do
    it 'saves the submitted movie and redirects with confirmation' do
      attributes = { title: 'Manhunter', rating: 'R', description: 'A thriller', release_date: '1986-08-15' }
      expect {
        post :add_movie, params: { movie: attributes }
      }.to change(Movie, :count).by(1)
      expect(Movie.last).to have_attributes(title: 'Manhunter', rating: 'R', description: 'A thriller')
      expect(Movie.last.release_date.to_date).to eq(Date.new(1986, 8, 15))
      expect(response).to redirect_to('/search')
      expect(flash[:success]).to eq('Manhunter was successfully added to RottenPotatoes.')
    end
  end
end

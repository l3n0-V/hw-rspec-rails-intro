require 'spec_helper'
require 'rails_helper'

describe Movie, type: :model do
  describe '.find_in_tmdb' do
    let(:url) { 'https://api.themoviedb.org/3/search/movie' }

    it 'calls Faraday with the title, API key and optional filters' do
      expect(Faraday).to receive(:get).with(url, {
        api_key: 'test-key', query: 'This Life + 10', year: '2006', language: 'en'
      }).and_call_original
      Movie.find_in_tmdb({ title: 'This Life + 10', release_year: '2006', language: 'en' }, 'test-key')
    end

    it 'omits blank years and the all-languages option' do
      Movie.find_in_tmdb({ title: 'hacker', release_year: '', language: 'all' }, 'test-key')
      expect(WebMock).to have_requested(:get, url).with(query: { api_key: 'test-key', query: 'hacker' })
    end

    it 'filters by original language only when English Only is selected' do
      results = [
        { title: 'The Ring', original_language: 'en' },
        { title: 'Ring', original_language: 'ja' }
      ]
      stub_request(:get, %r{https://api\.themoviedb\.org/3/search/movie})
        .to_return(body: { results: results }.to_json)

      english = Movie.find_in_tmdb({ title: 'Ring', language: 'en' }, 'test-key')
      all = Movie.find_in_tmdb({ title: 'Ring', language: 'all' }, 'test-key')
      expect(english.map(&:title)).to eq(['The Ring'])
      expect(all.map(&:title)).to eq(['The Ring', 'Ring'])
    end

    it 'maps each result to an unsaved movie' do
      movies = Movie.find_in_tmdb({ title: 'Olympics', release_year: '2000' }, 'test-key')
      expect(movies.map(&:title)).to eq(['Sydney 2000 Olympics Opening Ceremony',
                                        'Sydney 2000 Olympics Closing Ceremony'])
      expect(movies).to all(be_new_record)
      expect(movies.map(&:rating)).to eq(%w[R R])
      expect(movies.first.description).to start_with('Coverage of the glorious')
      expect(movies.first.release_date.to_date).to eq(Date.new(2000, 9, 15))
    end
  end
end

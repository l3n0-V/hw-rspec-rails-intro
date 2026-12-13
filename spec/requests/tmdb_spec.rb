require 'rails_helper'

describe 'TMDb search', type: :request do
  it 'shows the form without a results table on initial load or an invalid search' do
    get '/search'
    assert_select 'form#tmdb_form[action="/search"][method="get"]' do
      %w[movie_title_field movie_year_field language_en language_all tmdb_submit].each do |id|
        assert_select "input##{id}"
      end
    end
    assert_select 'table#search_movies', count: 0
    get '/search', params: { title: '' }
    assert_select '.alert-warning', /Please fill in all required fields!/
    assert_select 'table#search_movies', count: 0
  end

  it "shows a warning without a table when TMDb returns no results" do
    stub_request(:get, %r{https://api\.themoviedb\.org/3/search/movie}).to_return(body: { results: [] }.to_json)
    get "/search", params: { title: "Unknown" }
    assert_select ".alert-warning", /No movies found with given parameters!/
    assert_select "table#search_movies", count: 0
  end

  it 'adds only the selected result and shows it on the home page' do
    expect {
      get '/search', params: { title: 'Olympics', release_year: '2000', language: 'all' }
    }.not_to change(Movie, :count)
    forms = assert_select 'table#search_movies tbody tr form[method="post"]', count: 2
    form = forms.last
    fields = form.css('input[type="hidden"]').to_h { |input| [input['name'], input['value']] }
    expect {
      post form['action'], params: Rack::Utils.parse_nested_query(fields.to_query)
    }.to change(Movie, :count).by(1)
    follow_redirect!
    title = 'Sydney 2000 Olympics Closing Ceremony'
    expect(response.body).to include("#{title} was successfully added to RottenPotatoes.")
    get movies_path
    assert_select '#movies tbody th', text: title
  end
end

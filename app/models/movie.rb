class Movie < ApplicationRecord
  def self.all_ratings
    %w[G PG PG-13 R]
  end

  def self.with_ratings(ratings, sort_by)
    if ratings.nil?
      all.order sort_by
    else
      where(rating: ratings.map(&:upcase)).order sort_by
    end
  end

  def self.find_in_tmdb(search_terms, api_key = ENV['TMDB_API_KEY'])
    query = { api_key: api_key, query: search_terms[:title] }
    query[:year] = search_terms[:release_year] if search_terms[:release_year].present?
    query[:language] = 'en' if search_terms[:language] == 'en'

    response = Faraday.get('https://api.themoviedb.org/3/search/movie', query)
    return [] unless response.success?

    results = JSON.parse(response.body).fetch('results')
    results.select! { |result| result['original_language'] == 'en' } if query[:language] == 'en'

    results.map do |result|
      new(title: result['title'], description: result['overview'],
          release_date: result['release_date'], rating: 'R')
    end
  end
end

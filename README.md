# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

This is a Ruby on Rails application that allows users to search for weather details for a given US address or zipcode. The application uses the Weather.gov API for weather and forecast data and caches results to improve performance.

* Ruby version: 3.2.9

* Dependencies:
    1. geocoder gem - For converting the address or a zipcode into latitude and longitude
    2. weather_gov_api gem - For fetching current temperature and forecast details of a given latitude and longitude
    3. redis - To maintain the weather details of a given address or a zipcode for the required time in cache
    4. rspec gem - To run the unit test cases written using RSpec

* How to run the test suite:
  bundle exec rspec

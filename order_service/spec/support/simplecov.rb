if ENV['COVERAGE']
  require 'simplecov'
  
  SimpleCov.start 'rails' do
    add_filter '/spec/'
    add_filter '/config/'
    add_filter '/vendor/'
    
    add_group 'Models', 'app/models'
    add_group 'Controllers', 'app/controllers'
    add_group 'Services', 'app/services'
    add_group 'Serializers', 'app/serializers'
    add_group 'Repositories', 'app/repositories'
    
    minimum_coverage 90
    minimum_coverage_by_file 80
  end
end

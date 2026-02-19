class OrdersSchema < GraphQL::Schema
  query Types::QueryType
  mutation Types::MutationType

  # Use GraphQL::Execution::Interpreter for better performance
  use GraphQL::Execution::Interpreter
  use GraphQL::Analysis::AST

  # Use GraphQL::Pagination::Connections for pagination
  use GraphQL::Pagination::Connections

  # Error handling
  rescue_from(ActiveRecord::RecordNotFound) do |err, obj, args, ctx, field|
    raise GraphQL::ExecutionError, "#{field.type.unwrap.graphql_name} not found"
  end

  rescue_from(ActiveRecord::RecordInvalid) do |err, obj, args, ctx, field|
    raise GraphQL::ExecutionError, err.record.errors.full_messages.join(", ")
  end
end

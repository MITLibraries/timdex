module Types
  class TitleAuthorBoostInput < Types::BaseInputObject
    argument :title, String, required: true
    argument :author, String, required: true
  end
end

module Api
  module V1
    class TagsController < ApplicationController
      include ErrorHandling

      before_action :set_tag, only: [:destroy]

      def index
        tags = Tag.all
        render json: tags.as_json(only: %i[id name is_system])
      end

      def create
        tag = Tag.create!(tag_params.merge(is_system: false))
        render json: tag.as_json(only: %i[id name is_system]), status: :created
      end

      def destroy
        @tag.destroy!
        head :no_content
      end

      private

      def set_tag
        @tag = Tag.find(params.expect(:id))
      end

      def tag_params
        params.expect(tag: [:name])
      end
    end
  end
end

# frozen_string_literal: true

require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  def icon_for(file_name)
    filetype_icon(file_name)[/fa-[a-z-]+/]
  end

  def test_filetype_icon
    assert_equal "fa-file-pdf", icon_for("document.pdf")
    assert_equal "fa-file-excel", icon_for("document.xlsx")
    assert_equal "fa-file-archive", icon_for("document.zip")
    assert_equal "fa-file", icon_for("document.txt")
  end
end

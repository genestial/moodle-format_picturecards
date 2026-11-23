@format @format_picturecards @javascript @_file_upload
Feature: Teachers customise activity cards
  In order to distinguish activities visually
  As an editing teacher
  I can choose icons and raster images without changing learner access

  Background:
    Given the following "users" exist:
      | username | firstname | lastname | email               |
      | teacher1 | Teacher   | One      | teacher@example.com |
      | student1 | Student   | One      | student@example.com |
    And the following "courses" exist:
      | fullname          | shortname | format       | numsections | enablecompletion |
      | PictureCards demo | SUB       | picturecards | 2           | 1                |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | SUB    | editingteacher |
      | student1 | SUB    | student        |
    And the following "activities" exist:
      | activity | course | name          | section | idnumber | content       | contentformat |
      | page     | SUB    | Reading notes | 1       | reading  | Reading notes | 1             |

  Scenario: Tile appearance opens from the card without following the activity link
    Given I am on the "PictureCards demo" course page logged in as teacher1
    And I turn editing mode on
    When I click on ".format-picturecards-appearance" "css_element" in the "Reading notes" "activity"
    Then I should see "Tile style" in the ".modal.show" "css_element"
    And I set the field "Tile style" to "Image"
    And I wait until ".modal.show .filemanager.fm-loaded" "css_element" exists
    And I set the field "Tile style" to "Icon"
    And I click on ".modal.show .format-picturecards-iconselect-toggle" "css_element"
    And ".modal.show .format-picturecards-iconselect-menu[aria-labelledby], .modal.show .format-picturecards-iconselect-menu[aria-label]" "css_element" should exist
    And I click on ".modal.show .format-picturecards-iconselect-toggle" "css_element"
    And I click on "Cancel" "button" in the ".modal.show" "css_element"
    And ".modal.show" "css_element" should not exist

  Scenario: Custom icons persist and remain present after AJAX editing
    Given I am on the "Reading notes" "page activity editing" page logged in as teacher1
    And I expand all fieldsets
    When I set the following fields to these values:
      | Media type | Use custom icon |
      | Custom icon | Reading        |
    And I press "Save and return to course"
    Then ".format-picturecards-customicon .fa-book-open" "css_element" should exist
    And I turn editing mode on
    When I set the field "Edit title" in the "Reading notes" "activity" to "Updated reading notes"
    Then ".format-picturecards-customicon .fa-book-open" "css_element" should exist
    And I am on "PictureCards demo" course homepage
    And I should see "Updated reading notes"
    And ".format-picturecards-customicon .fa-book-open" "css_element" should exist
    And I log out
    And I am on the "PictureCards demo" course page logged in as student1
    And ".format-picturecards-topic-card" "css_element" should exist
    When I click on ".format-picturecards-topic-card:first-child h3 a" "css_element"
    And ".format-picturecards-customicon .fa-book-open" "css_element" should exist

  Scenario: Upload and replace an image, then return to a default icon
    Given I am on the "Reading notes" "page activity editing" page logged in as teacher1
    And I expand all fieldsets
    When I set the field "Media type" to "Use uploaded image"
    And I upload "course/format/picturecards/tests/fixtures/badge.png" file to "Activity image" filemanager
    And I press "Save and return to course"
    Then ".format-picturecards-image" "css_element" should exist
    When I am on the "Reading notes" "page activity editing" page
    And I expand all fieldsets
    And I set the field "Media type" to "Use default activity icon"
    And I press "Save and return to course"
    Then ".format-picturecards-image" "css_element" should not exist
    And ".format-picturecards-media .activityicon" "css_element" should exist

  Scenario: Choose a picture for a topic independently of activity cards
    Given I am on the "PictureCards demo" course page logged in as teacher1
    And I turn editing mode on
    When I click on "Topic appearance" "button" in the "li[data-for='section'][data-number='1']" "css_element"
    And I wait until ".modal.show .filemanager.fm-loaded .fp-btn-add" "css_element" exists
    And I upload "course/format/picturecards/tests/fixtures/badge.png" file to "Topic picture" filemanager
    And I press "Save changes"
    Then ".format-picturecards-topic-cover img" "css_element" should exist
    When I am on "PictureCards demo" course homepage
    Then ".format-picturecards-topic-cover img" "css_element" should exist
    And I log out
    And I am on the "PictureCards demo" course page logged in as student1
    And ".format-picturecards-topic-cover img" "css_element" should exist
    And "[data-picturecards-topic-appearance]" "css_element" should not exist

  Scenario: A topic can show a built-in icon and keep its saved picture
    Given I am on the "PictureCards demo" course page logged in as teacher1
    And I turn editing mode on
    When I click on "Topic appearance" "button" in the "li[data-for='section'][data-number='1']" "css_element"
    And I wait until ".modal.show .filemanager.fm-loaded .fp-btn-add" "css_element" exists
    And I upload "course/format/picturecards/tests/fixtures/badge.png" file to "Topic picture" filemanager
    And I press "Save changes"
    And I click on "Topic appearance" "button" in the "li[data-for='section'][data-number='1']" "css_element"
    And I wait until ".modal.show select[name='mediatype']" "css_element" exists
    And I wait until ".modal.show .format-picturecards-iconselect-toggle" "css_element" exists
    And I set the field "Media type" to "Use custom icon"
    And I set the field "Custom icon" to "Lab"
    And I press "Save changes"
    Then ".format-picturecards-topic-cover .fa-flask" "css_element" should exist
    And ".format-picturecards-topic-cover img" "css_element" should not exist
    When I click on "Topic appearance" "button" in the "li[data-for='section'][data-number='1']" "css_element"
    And I wait until ".modal.show select[name='mediatype']" "css_element" exists
    And I set the field "Media type" to "Use uploaded image"
    And I press "Save changes"
    Then ".format-picturecards-topic-cover img" "css_element" should exist

  Scenario: One layout control changes the whole course
    Given I am on the "PictureCards demo" course page logged in as teacher1
    Then ".format-picturecards-course-toolbar [data-picturecards-layout='list']" "css_element" should exist
    And ".format-picturecards-toolbar [data-picturecards-layout]" "css_element" should not exist
    And ".format-picturecards-topic-grid" "css_element" should exist
    When I click on "List" "button" in the ".format-picturecards-course-toolbar" "css_element"
    Then ".course-content.format-picturecards-list" "css_element" should exist
    And ".format-picturecards-course-body.format-picturecards-list" "css_element" should exist
    And ".format-picturecards-course-toolbar [data-picturecards-layout='list'][aria-pressed='true']" "css_element" should exist

  Scenario: Learners can change layouts and open a topic with the keyboard
    Given I am on the "PictureCards demo" course page logged in as student1
    When I set the focus on the ".format-picturecards-course-toolbar [data-picturecards-layout='list']" "css_element"
    And I press enter
    Then ".format-picturecards-course-toolbar [data-picturecards-layout='list'][aria-pressed='true']" "css_element" should exist
    When I set the focus on the ".format-picturecards-course-toolbar [data-picturecards-layout='tiles']" "css_element"
    And I press enter
    Then ".format-picturecards-course-toolbar [data-picturecards-layout='tiles'][aria-pressed='true']" "css_element" should exist
    When I set the focus on the ".format-picturecards-topic-card:first-child h3 a" "css_element"
    And I press enter
    Then I should see "Reading notes"

  Scenario: Learners can navigate the course on a narrow viewport
    Given I am on the "PictureCards demo" course page logged in as student1
    When I change viewport size to "425x750"
    And I click on "Close course index" "button"
    And I click on "List" "button" in the ".format-picturecards-course-toolbar" "css_element"
    Then ".format-picturecards-course-toolbar [data-picturecards-layout='list'][aria-pressed='true']" "css_element" should exist
    When I click on "Tiles" "button" in the ".format-picturecards-course-toolbar" "css_element"
    And I click on ".format-picturecards-topic-card:first-child h3 a" "css_element"
    Then I should see "Reading notes"

  Scenario: Completion controls remain separate from the activity card link
    Given the following "activity" exists:
      | activity   | page             |
      | course     | SUB              |
      | section    | 1                |
      | name       | Completable page |
      | completion | 1                |
    And I am on the "PictureCards demo" course page logged in as student1
    When I click on ".format-picturecards-topic-card:first-child h3 a" "css_element"
    Then the manual completion button of "Completable page" is displayed as "Mark as done"
    When I toggle the manual completion state of "Completable page"
    Then the manual completion button of "Completable page" is displayed as "Done"
    And I should see "Reading notes"

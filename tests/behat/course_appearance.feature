@format @format_picturecards @javascript
Feature: Course appearance options
  Teachers can hide an empty General section and use the theme's course header.

  Background:
    Given the following "courses" exist:
      | fullname              | shortname | format       | numsections | newsitems |
      | Appearance test course | APPEAR    | picturecards | 1           | 0         |

  Scenario: Hide empty General and use the normal course header
    Given I am on the "APPEAR" "course editing" page logged in as "admin"
    And I expand all fieldsets
    When I set the following fields to these values:
      | Hide General when empty  | Yes |
      | Use custom course header | No  |
    And I press "Save and display"
    Then ".format-picturecards-course-hero" "css_element" should not exist
    And "#page-header .page-header-headings" "css_element" should be visible
    And ".course-content [data-for='section'][data-number='0']" "css_element" should not exist
    And "#courseindex .courseindex-section[data-number='0']" "css_element" should not exist
    When I turn editing mode on
    Then ".course-content [data-for='section'][data-number='0']" "css_element" should exist
    And "#courseindex .courseindex-section[data-number='0']" "css_element" should exist
    When I am on the "APPEAR" "course editing" page
    And I expand all fieldsets
    Then the field "Hide General when empty" matches value "Yes"
    And the field "Use custom course header" matches value "No"
    When I set the field "Use custom course header" to "Yes"
    And I press "Save and display"
    Then ".format-picturecards-course-hero" "css_element" should exist

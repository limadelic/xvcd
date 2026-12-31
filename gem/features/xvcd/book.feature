Feature: The book opens in the browser beside a real shell

  Scenario: One command opens the book in the browser
    When I run xvcd
    Then the output says the guide is open at a 127.0.0.1 address
    And the browser was given that address

  Scenario: With no internet xvcd says so in one line and ends
    Given the internet is down
    When I run xvcd
    Then the error says "The book comes from the internet. Connect, then run xvcd again. (connect)"
    And xvcd ends with exit 1

  Scenario: A clicked line stands at the prompt and does not run by itself
    Given the reader has a dude named "donny"
    And I run xvcd and open the page
    And the reader has a shell open
    When the page clicks "dude ls"
    Then the shell shows "dude ls"
    When the reader clears the line and types "dude version" and presses Enter
    Then the shell shows "0.2.7" and never "donny"

  Scenario: The reader's Enter runs the clicked line
    Given the reader has a dude named "donny"
    And I run xvcd and open the page
    And the reader has a shell open
    When the page clicks "dude ls"
    And the reader presses Enter
    Then the shell shows "donny"

  Scenario: A click while Claude has the shell says so
    Given I run xvcd and open the page
    And the reader has a shell open
    When the reader types "claude" and presses Enter
    Then the shell shows "claude-up"
    When the page clicks "echo clicked"
    Then the page gets a 409 that names "claude"

  Scenario: Ctrl-C ends the book and the shell with all in it
    Given I run xvcd and open the page
    And the reader has a shell open
    When I press Ctrl-C
    Then xvcd ends with exit 0
    And no process of the shell is alive

  Scenario: A second Ctrl-C ends the book and the shell the same way
    Given I run xvcd and open the page
    And the reader has a shell open
    When I press Ctrl-C two times
    Then xvcd ends with exit 0
    And no process of the shell is alive

  Scenario: A page from another place cannot reach the shell
    Given I run xvcd and open the page
    When a page from "http://elsewhere.example" sends a line to the shell
    Then the answer is 403

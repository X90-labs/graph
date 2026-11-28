package com.graph.mobile.ui.main

import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithText
import com.graph.mobile.MainActivity
import org.junit.Rule
import org.junit.Test

class MainScreenTest {
  @get:Rule val composeTestRule = createAndroidComposeRule<MainActivity>()

  @Test
  fun starterTitleIsDisplayed() {
    composeTestRule.onNodeWithText("Graph Research Labs").assertExists()
  }
}

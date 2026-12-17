package com.gujaratsafar.gujarat_safar

import com.ryanheise.audioservice.AudioServiceActivity

// Shares its Flutter engine with the music service, so songs carry on
// when the app is in the background.
class MainActivity : AudioServiceActivity()

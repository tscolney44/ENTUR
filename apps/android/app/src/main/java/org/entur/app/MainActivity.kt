package org.entur.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

private val Ink = Color(0xFF090B10)
private val Gold = Color(0xFFE5B75B)
private val Muted = Color(0xFF9CA8BA)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme {
                Surface(modifier = Modifier.fillMaxSize(), color = Ink) {
                    EnturHome()
                }
            }
        }
    }
}

@Composable
private fun EnturHome() {
    val shelves = listOf("New on ENTUR", "Movies", "Series")
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Brush.verticalGradient(listOf(Color(0xFF202C40), Ink)))
            .padding(horizontal = 24.dp, vertical = 20.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text("ENTUR", color = Gold, fontSize = 28.sp, fontWeight = FontWeight.ExtraBold, letterSpacing = 4.sp)
            Spacer(Modifier.weight(1f))
            Text("MIZO ENTERTAINMENT", color = Muted, fontSize = 10.sp, letterSpacing = 2.sp)
        }
        Spacer(Modifier.height(48.dp))
        Text("STORIES THAT FEEL LIKE HOME", color = Gold, fontSize = 11.sp, letterSpacing = 3.sp)
        Spacer(Modifier.height(14.dp))
        Text("Mizo stories.\nOne home.", color = Color.White, fontSize = 42.sp, lineHeight = 46.sp, fontWeight = FontWeight.Bold)
        Spacer(Modifier.height(14.dp))
        Text(
            "Discover Mizo-dubbed movies and series. Sign in to stream and keep your place across devices.",
            color = Muted, fontSize = 15.sp, lineHeight = 23.sp
        )
        Spacer(Modifier.height(22.dp))
        Button(
            onClick = { },
            colors = ButtonDefaults.buttonColors(containerColor = Gold, contentColor = Ink),
            shape = RoundedCornerShape(9.dp)
        ) { Text("Explore ENTUR", fontWeight = FontWeight.Bold) }
        Spacer(Modifier.height(38.dp))
        shelves.forEach { shelf ->
            Text(shelf, color = Color.White, fontSize = 20.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(12.dp))
            LazyRow(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                items(listOf("Discover", "Mizo stories", "Coming soon")) { title ->
                    Card(
                        modifier = Modifier.width(150.dp).height(112.dp),
                        colors = CardDefaults.cardColors(containerColor = Color(0xFF182131)),
                        shape = RoundedCornerShape(10.dp)
                    ) {
                        Box(Modifier.fillMaxSize().padding(12.dp), contentAlignment = Alignment.BottomStart) {
                            Text(title, color = Color.White, fontWeight = FontWeight.SemiBold)
                        }
                    }
                }
            }
            Spacer(Modifier.height(22.dp))
        }
        Spacer(Modifier.weight(1f))
        Text("ENTUR · Phone · Tablet · Android TV", color = Muted, fontSize = 11.sp)
    }
}

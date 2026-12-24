const weatherBox = document.createElement('div');
weatherBox.style.cssText = 'margin-bottom:10px;text-align:center';
document.getElementById('overlay').prepend(weatherBox);

async function updateWeather() {
  try {
    const configResponse = await fetch("weather-config.json",{cache:"no-store"});
    if(!configResponse.ok){weatherBox.textContent="";return;}
    const config = await configResponse.json();
    if(config.enabled!==true || !Number.isFinite(config.latitude) || !Number.isFinite(config.longitude) || Math.abs(config.latitude)>90 || Math.abs(config.longitude)>180){weatherBox.textContent="";return;}
    const params = new URLSearchParams({
      latitude: String(config.latitude), longitude: String(config.longitude),
      current: "temperature_2m,weather_code,is_day",
      daily: "temperature_2m_max,temperature_2m_min",
      temperature_unit: "fahrenheit", timezone: "auto", forecast_days: "1"
    });
    const url = 'https://api.open-meteo.com/v1/forecast?' + params.toString();
    const response = await fetch(url);
    if (!response.ok) throw new Error();
    const data = await response.json();
    const c = data.current;
    const code = c.weather_code;
    let icon = '☁️', condition = 'Cloudy';

    if(code===0){
      icon=c.is_day?'☀️':'🌙';
      condition='Clear';
    }else if(code<=2){
      icon=c.is_day?'🌤️':'☁️';
      condition='Partly cloudy';
    }else if(code===45||code===48){
      icon='🌫️'; condition='Fog';
    }else if(code>=95){
      icon='⛈️'; condition='Thunderstorms';
    }else if((code>=71&&code<=77)||code===85||code===86){
      icon='❄️'; condition='Snow';
    }else if(code>=51){
      icon='🌧️'; condition='Rain';
    }

    const temp=Math.round(c.temperature_2m);
    const hi=Math.round(data.daily.temperature_2m_max[0]);
    const lo=Math.round(data.daily.temperature_2m_min[0]);

    weatherBox.textContent = `${icon} ${temp}°F · ${condition} · H ${hi}° / L ${lo}°`;
    weatherBox.style.fontSize = "18px";
  } catch(e) {
    weatherBox.textContent='Weather unavailable';
  }
}
updateWeather();
setInterval(updateWeather,900000);

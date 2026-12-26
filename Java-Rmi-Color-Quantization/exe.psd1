@{
  Name = 'RenkIndirgeme'
  Main = 'DSClient.Client'
  # Sunucular konsol penceresinde çalışır; istemciden önce açılmalı
  Launchers = @{
    OctreeSunucu    = @{ Main = 'DSOctreeServer.OctreeServer'; Console = $true }
    MedianCutSunucu = @{ Main = 'DSMedianCutServer.MedianCutServer'; Console = $true }
  }
}

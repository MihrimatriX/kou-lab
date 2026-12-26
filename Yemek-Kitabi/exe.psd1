@{
  Name = 'YemekKitabi'
  Main = 'com.yazlab.TarifUygulamasi'
  Data = @('yemek_kitabi.db')
  JavaOptions = @('--enable-native-access=ALL-UNNAMED')  # sqlite-jdbc yerel kitaplığı
}

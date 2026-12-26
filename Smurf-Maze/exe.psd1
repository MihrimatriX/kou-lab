@{
  Name = 'SmurfMaze'
  Main = 'data.Boot'
  JavaOptions = @(
    '-Djava.library.path=$APPDIR',            # lwjgl64.dll app klasöründe
    '--enable-native-access=ALL-UNNAMED',
    '--sun-misc-unsafe-memory-access=allow'   # LWJGL 2, sun.misc.Unsafe kullanıyor
  )
}

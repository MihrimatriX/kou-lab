package yazlab11;

import java.io.BufferedWriter;
import java.io.FileWriter;
import java.io.IOException;
import java.nio.charset.StandardCharsets;

/**
 * Oyun olaylarini dosyaya yazar; ayrica {@link System#out}'a yazar (Maven/CMD penceresinde gorunur).
 * Konsoldaki Turkce karakterler bozuksa: calistirmadan once {@code chcp 65001} veya UTF-8 terminal kullanin.
 * Sadece dosya icin: {@code -Dyazlab11.consoleLog=false}
 */
public class Logger
{
	private static final boolean CONSOLE_LOG = !"false".equalsIgnoreCase(System.getProperty("yazlab11.consoleLog", "true"));

	public static void logPlayer(String playerName, String action)
	{
		String message = String.format("[%s oyuncusu] %s",playerName,action);
		if (CONSOLE_LOG)
			System.out.println(message);
		try
		{
			BufferedWriter writer = new BufferedWriter(new FileWriter(String.format("%s_oyuncusu_hareketleri.txt",playerName),StandardCharsets.UTF_8,true));
			writer.append(message);
			writer.newLine();
			writer.close();
		}
		catch (IOException e)
		{
			e.printStackTrace();
		}
	}

	public static void log(String text)
	{
		if (CONSOLE_LOG)
			System.out.println(text);
	}
}


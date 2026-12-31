package io.github.zhuozhuo219.industrial.core;

import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import net.fabricmc.api.ModInitializer;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class MetadataTest {
    private JsonObject metadata() throws IOException {
        try (var input = getClass().getResourceAsStream("/fabric.mod.json")) {
            assertNotNull(input);
            return JsonParser.parseString(new String(input.readAllBytes(), StandardCharsets.UTF_8))
                    .getAsJsonObject();
        }
    }

    @Test
    void expandsRequiredMetadata() throws IOException {
        var mod = metadata();
        assertEquals(1, mod.get("schemaVersion").getAsInt());
        assertEquals(IndustrialCore.ID, mod.get("id").getAsString());
        assertFalse(mod.toString().contains("${"));
        assertFalse(mod.get("version").getAsString().isBlank());
        assertEquals(java.util.Set.of("minecraft", "fabricloader", "fabric-api", "java"),
                mod.getAsJsonObject("depends").keySet());
    }

    @Test
    void separatesEntrypoints() throws IOException {
        var entries = metadata().getAsJsonObject("entrypoints");
        assertEquals(IndustrialCore.class.getName(), entries.getAsJsonArray("main").get(0).getAsString());
        assertTrue(ModInitializer.class.isAssignableFrom(IndustrialCore.class));
        assertEquals(IndustrialCore.class.getPackageName() + ".client.IndustrialCoreClient",
                entries.getAsJsonArray("client").get(0).getAsString());
    }
}

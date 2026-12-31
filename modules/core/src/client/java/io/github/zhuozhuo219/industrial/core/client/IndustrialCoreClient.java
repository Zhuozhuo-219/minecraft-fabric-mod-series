package io.github.zhuozhuo219.industrial.core.client;

import io.github.zhuozhuo219.industrial.core.IndustrialCore;
import net.fabricmc.api.ClientModInitializer;

public final class IndustrialCoreClient implements ClientModInitializer {
    @Override
    public void onInitializeClient() {
        IndustrialCore.LOGGER.info("[industrial_core] client initialized");
    }
}

package io.github.zhuozhuo219.industrial.core;

import net.fabricmc.api.ModInitializer;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public final class IndustrialCore implements ModInitializer {
    public static final String ID = "industrial_core";
    public static final Logger LOGGER = LoggerFactory.getLogger(ID);

    @Override
    public void onInitialize() {
        LOGGER.info("[industrial_core] common initialized");
    }
}

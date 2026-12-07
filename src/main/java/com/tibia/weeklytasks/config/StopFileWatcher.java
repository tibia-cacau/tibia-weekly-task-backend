package com.tibia.weeklytasks.config;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.SpringApplication;
import org.springframework.context.ConfigurableApplicationContext;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

/**
 * Shuts the application down when the stop file appears.
 *
 * <p>On the shared host each SSH session runs in its own process namespace, so
 * {@code stop.sh} cannot find this process with {@code ps} or {@code kill} it. The
 * file system is shared, though: {@code stop.sh} creates the file and the app exits
 * by itself. Only the account owner can write in its home directory.</p>
 */
@Slf4j
@Component
public class StopFileWatcher {

    private static final long CHECK_INTERVAL_MS = 3000;

    private final Path stopFile;
    private final ConfigurableApplicationContext context;

    public StopFileWatcher(@Value("${app.stop-file:backend.stop}") String stopFile, ConfigurableApplicationContext context) {
        this.stopFile = Path.of(stopFile).toAbsolutePath();
        this.context = context;
    }

    @Scheduled(fixedDelay = CHECK_INTERVAL_MS, initialDelay = CHECK_INTERVAL_MS)
    public void checkStopFile() {
        if (!Files.exists(stopFile)) {
            return;
        }
        deleteStopFile();
        log.warn("Stop file {} found: shutting down", stopFile);
        // Close the context outside the scheduler thread, which the shutdown itself stops.
        Thread shutdown = new Thread(() -> System.exit(SpringApplication.exit(context, () -> 0)), "stop-file-shutdown");
        shutdown.start();
    }

    private void deleteStopFile() {
        try {
            Files.deleteIfExists(stopFile);
        } catch (IOException exception) {
            log.error("Could not delete stop file {}: the next start would stop again", stopFile, exception);
        }
    }
}

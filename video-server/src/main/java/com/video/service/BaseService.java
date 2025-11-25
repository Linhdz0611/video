package com.video.service;

import com.video.util.LogUtil;
import java.sql.SQLException;

/**
 * Base service class with common functionality
 * Provides error handling, logging, and transaction support
 */
public abstract class BaseService {
    
    protected final String serviceName;
    
    protected BaseService(String serviceName) {
        this.serviceName = serviceName;
    }
    
    /**
     * Execute operation with error handling and logging
     */
    protected <T> T executeWithLogging(String operation, ServiceOperation<T> op) {
        long startTime = System.currentTimeMillis();
        
        try {
            LogUtil.debug(serviceName, "Starting: " + operation);
            T result = op.execute();
            long duration = System.currentTimeMillis() - startTime;
            LogUtil.logPerformance(serviceName, operation, duration);
            return result;
            
        } catch (SQLException e) {
            LogUtil.error(serviceName, "Database error in " + operation, e);
            throw new ServiceException("Database error: " + e.getMessage(), e);
        } catch (Exception e) {
            LogUtil.error(serviceName, "Error in " + operation, e);
            throw new ServiceException("Operation failed: " + e.getMessage(), e);
        }
    }
    
    /**
     * Execute operation without return value
     */
    protected void executeVoidWithLogging(String operation, VoidServiceOperation op) {
        executeWithLogging(operation, () -> {
            op.execute();
            return null;
        });
    }
    
    /**
     * Validate required parameter
     */
    protected void requireNonNull(Object value, String paramName) {
        if (value == null) {
            throw new IllegalArgumentException(paramName + " cannot be null");
        }
    }
    
    /**
     * Validate string parameter
     */
    protected void requireNonEmpty(String value, String paramName) {
        if (value == null || value.trim().isEmpty()) {
            throw new IllegalArgumentException(paramName + " cannot be empty");
        }
    }
    
    /**
     * Validate positive number
     */
    protected void requirePositive(int value, String paramName) {
        if (value <= 0) {
            throw new IllegalArgumentException(paramName + " must be positive");
        }
    }
    
    /**
     * Functional interface for operations that return a value
     */
    @FunctionalInterface
    protected interface ServiceOperation<T> {
        T execute() throws Exception;
    }
    
    /**
     * Functional interface for operations without return value
     */
    @FunctionalInterface
    protected interface VoidServiceOperation {
        void execute() throws Exception;
    }
    
    /**
     * Custom service exception
     */
    public static class ServiceException extends RuntimeException {
        public ServiceException(String message) {
            super(message);
        }
        
        public ServiceException(String message, Throwable cause) {
            super(message, cause);
        }
    }
}


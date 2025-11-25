package com.video.listener;
import com.video.tcp.TCPServer;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

@WebListener
public class TCPServerListener implements ServletContextListener {
    private TCPServer tcpServer;
    private Thread tcpThread;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("Starting TCP Server...");
        tcpServer = new TCPServer();
        tcpThread = new Thread(tcpServer);
        tcpThread.start();
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println("Stopping TCP Server...");
        if (tcpServer != null) {
            tcpServer.stop();
        }
        if (tcpThread != null) {
            try {
                tcpThread.join(5000);
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }
    }
}
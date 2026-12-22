package com.duojia;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.jdbc.autoconfigure.DataSourceAutoConfiguration;

/**
 * 启动程序
 * 
 * @author ruoyi
 */
@SpringBootApplication(exclude = { DataSourceAutoConfiguration.class })
public class DuojiaApplication
{
    public static void main(String[] args)
    {
        // System.setProperty("spring.devtools.restart.enabled", "false");
        SpringApplication.run(DuojiaApplication.class, args);
        System.out.println("----------------------------------------------------------");
        System.out.println("   欢迎使用  山西铎迦科技 · 环球商贸数字化管理系统");
        System.out.println("   启动时间：" + java.time.LocalDateTime.now());
        System.out.println("-------------------启动成功!---------------------");
    }
}

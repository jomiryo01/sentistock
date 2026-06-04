package com.sentistock.util;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;
import java.util.Properties;

public class EmailSender {

    private static final String SMTP_HOST = System.getenv("EMAIL_SMTP_HOST");
    private static final String SMTP_PORT = System.getenv("EMAIL_SMTP_PORT");
    private static final String SMTP_USER = System.getenv("EMAIL_SMTP_USER");
    private static final String SMTP_PASS = System.getenv("EMAIL_SMTP_PASS");
    private static final String EMAIL_FROM = System.getenv("EMAIL_FROM");

    public static void sendPasswordResetEmail(String recipientEmail, String resetUrl) throws MessagingException {
        if (!isConfigured()) {
            throw new IllegalStateException("이메일 전송 설정이 구성되지 않았습니다. EMAIL_SMTP_HOST, EMAIL_SMTP_PORT, EMAIL_SMTP_USER, EMAIL_SMTP_PASS, EMAIL_FROM 환경 변수를 확인하세요.");
        }

        Properties props = new Properties();
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", SMTP_PORT);
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.connectiontimeout", "10000");
        props.put("mail.smtp.timeout", "10000");

        boolean useSsl = "465".equals(SMTP_PORT);
        if (useSsl) {
            props.put("mail.smtp.ssl.enable", "true");
        } else {
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.starttls.required", "true");
        }

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(SMTP_USER, SMTP_PASS);
            }
        });

        Message message = new MimeMessage(session);
        message.setFrom(new InternetAddress(EMAIL_FROM));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(recipientEmail));
        message.setSubject("[Sentistock] 비밀번호 재설정 안내");

        String html = "<div style='font-family: Inter, sans-serif; color: #111;'>"
                + "<h2 style='color: #fd6f22;'>Sentistock 비밀번호 재설정</h2>"
                + "<p>안녕하세요. 요청하신 비밀번호 재설정 링크를 아래 버튼 또는 URL을 통해 열어주세요.</p>"
                + "<a href='" + resetUrl + "' style='display: inline-block; padding: 12px 18px; background: #fd6f22; color: #fff; border-radius: 8px; text-decoration: none;'>비밀번호 재설정</a>"
                + "<p style='margin-top: 18px; font-size: 0.95rem; color: #6B7280;'>만약 버튼이 작동하지 않으면 아래 링크를 복사하여 브라우저에 붙여넣어 주세요.</p>"
                + "<p style='font-size: 0.95rem; word-break: break-all; color: #4B5563;'>" + resetUrl + "</p>"
                + "<p style='margin-top: 20px; font-size: 0.85rem; color: #9CA3AF;'>이 메일은 발신 전용입니다. 답장을 보내지 마세요.</p>"
                + "</div>";

        message.setContent(html, "text/html; charset=UTF-8");
        Transport.send(message);
    }

    private static boolean isConfigured() {
        return SMTP_HOST != null && !SMTP_HOST.isEmpty()
                && SMTP_PORT != null && !SMTP_PORT.isEmpty()
                && SMTP_USER != null && !SMTP_USER.isEmpty()
                && SMTP_PASS != null && !SMTP_PASS.isEmpty()
                && EMAIL_FROM != null && !EMAIL_FROM.isEmpty();
    }
}

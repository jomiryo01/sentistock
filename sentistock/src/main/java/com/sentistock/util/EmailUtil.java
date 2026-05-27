package com.sentistock.util;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeBodyPart;
import jakarta.mail.internet.MimeMessage;
import jakarta.mail.internet.MimeMultipart;

import java.util.Properties;

public class EmailUtil {

    /**
     * toEmail: 비밀번호 재설정 안내를 받을 대상 이메일입니다.
     * EMAIL_SMTP_* 및 EMAIL_FROM은 발신 SMTP 서버/계정 정보이며
     * 특정 수신자 이메일이 아니라 메일 발송자 정보를 설정하는 용도입니다.
     */
    public static void sendPasswordResetEmail(String toEmail) throws MessagingException {
        sendPasswordResetEmail(toEmail, null);
    }

    public static void sendPasswordResetEmail(String toEmail, String resetLink) throws MessagingException {
        String host = System.getenv("EMAIL_SMTP_HOST");
        String port = System.getenv("EMAIL_SMTP_PORT");
        String user = System.getenv("EMAIL_SMTP_USER");
        String pass = System.getenv("EMAIL_SMTP_PASS");
        String from = System.getenv("EMAIL_FROM");

        if (host == null || port == null || user == null || pass == null || from == null) {
            throw new MessagingException("이메일 환경변수가 설정되지 않았습니다.");
        }

        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", host);
        props.put("mail.smtp.port", port);

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(user, pass);
            }
        });

        Message message = new MimeMessage(session);
        message.setFrom(new InternetAddress(from));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
        message.setSubject("[Sentistock] 비밀번호 재설정 안내");

        String textBody = "Sentistock 비밀번호 재설정 요청이 접수되었습니다.\n\n" +
                (resetLink != null ? "아래 링크를 클릭하여 비밀번호를 재설정하세요:\n" + resetLink + "\n\n" : "") +
                "이 링크는 1시간 동안 유효합니다.\n\n" +
                "요청한 적이 없다면 이 메일을 무시해주세요.";

        String htmlBody = "<html><body style=\"font-family:Arial,sans-serif;background:#f3f4f6;padding:20px;\">" +
                "<div style=\"max-width:600px;margin:0 auto;background:#ffffff;padding:24px;border-radius:16px;\">" +
                "<h2 style=\"color:#111111;\">Sentistock 비밀번호 재설정 요청</h2>" +
                "<p style=\"color:#4b5563;line-height:1.6;\">요청하신 비밀번호 재설정을 위해 아래 버튼을 클릭하세요.</p>" +
                (resetLink != null ?
                        "<p style=\"text-align:center;margin:28px 0;\">" +
                                "<a href=\"" + resetLink + "\" " +
                                "style=\"display:inline-block;padding:14px 26px;background:#fd6f22;color:#ffffff;text-decoration:none;border-radius:999px;font-weight:700;\">" +
                                "비밀번호 재설정" +
                                "</a>" +
                        "</p>" : "") +
                "<p style=\"color:#6b7280;line-height:1.6;\">이 링크는 1시간 동안 유효합니다.</p>" +
                "<p style=\"color:#6b7280;line-height:1.6;\">요청한 적이 없다면 이 메일을 무시해주세요.</p>" +
                "</div></body></html>";

        MimeBodyPart textPart = new MimeBodyPart();
        textPart.setText(textBody, "UTF-8");

        MimeBodyPart htmlPart = new MimeBodyPart();
        htmlPart.setContent(htmlBody, "text/html; charset=UTF-8");

        MimeMultipart multipart = new MimeMultipart("alternative");
        multipart.addBodyPart(textPart);
        multipart.addBodyPart(htmlPart);

        message.setContent(multipart);

        Transport.send(message);
    }
}
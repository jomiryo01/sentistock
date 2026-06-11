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

        String html = """
                <!DOCTYPE html>
                <html>
                <head>
                    <meta charset="utf-8">
                </head>
                <body style="margin: 0; padding: 0; background-color: #f3f4f6; -webkit-text-size-adjust: none; text-size-adjust: none;">
                    <table border="0" cellpadding="0" cellspacing="0" width="100%" style="background-color: #f3f4f6; padding: 40px 20px;">
                        <tr>
                            <td align="center" valign="top">
                                <!-- 메인 카드 컨테이너 -->
                                <table border="0" cellpadding="0" cellspacing="0" width="100%" style="max-width: 560px; background-color: #ffffff; border: 1px solid #e5e7eb; border-radius: 12px; box-shadow: 0 4px 12px rgba(0, 0, 0, 0.03); overflow: hidden;">
                                    <!-- 헤더 영역 (로고) -->
                                    <tr>
                                        <td align="center" style="padding: 32px 32px 24px 32px; border-bottom: 1px solid #f3f4f6;">
                                            <span style="font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Arial, sans-serif; font-size: 24px; font-weight: 800; color: #111827; letter-spacing: -0.02em;">
                                                <span style="color: #fd6f22;">Senti</span>stock
                                            </span>
                                        </td>
                                    </tr>
                                    <!-- 본문 영역 -->
                                    <tr>
                                        <td style="padding: 40px 32px 32px 32px; text-align: center;">
                                            <h2 style="font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Arial, sans-serif; font-size: 20px; font-weight: 700; color: #111827; margin: 0 0 16px 0;">
                                                비밀번호 재설정 안내
                                            </h2>
                                            <p style="font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Arial, sans-serif; font-size: 15px; line-height: 1.6; color: #4B5563; margin: 0 0 16px 0;">
                                                안녕하세요. Sentistock을 이용해 주셔서 감사합니다.<br>
                                                요청하신 비밀번호 재설정을 완료하려면 아래 버튼을 클릭하세요.
                                            </p>
                                            
                                            <table border="0" cellpadding="0" cellspacing="0" style="margin: 32px auto;">
                                                <tr>
                                                    <td align="center" style="border-radius: 8px; background-color: #fd6f22;">
                                                        <a href="{{RESET_URL}}" target="_blank" style="display: inline-block; padding: 14px 32px; font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Arial, sans-serif; font-size: 15px; font-weight: 600; color: #ffffff; text-decoration: none; border-radius: 8px; border: 1px solid #fd6f22;">
                                                            비밀번호 재설정
                                                        </a>
                                                    </td>
                                                </tr>
                                            </table>

                                            <!-- 안내 및 주의사항 카드 -->
                                            <div style="background-color: #F9FAFB; border: 1px solid #E5E7EB; border-radius: 8px; padding: 16px; margin: 32px 0 0 0; text-align: left;">
                                                <p style="font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Arial, sans-serif; font-size: 13px; font-weight: 700; color: #374151; margin: 0 0 8px 0;">
                                                    ⚠️ 안내 및 주의사항
                                                </p>
                                                <ul style="font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Arial, sans-serif; font-size: 12px; line-height: 1.6; color: #6B7280; margin: 0; padding-left: 20px;">
                                                    <li>이 비밀번호 재설정 링크는 발송 후 <strong>1시간 동안</strong>만 유효합니다.</li>
                                                    <li>본인이 요청하지 않은 경우 본 메일을 무시하시면 기존 비밀번호가 안전하게 유지됩니다.</li>
                                                </ul>
                                            </div>
                                        </td>
                                    </tr>
                                    <!-- 푸터 영역 -->
                                    <tr>
                                        <td align="center" style="padding: 0 32px 32px 32px;">
                                            <p style="font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Arial, sans-serif; font-size: 12px; line-height: 1.5; color: #9CA3AF; margin: 0;">
                                                본 메일은 발신 전용이며 회신되지 않습니다.<br>
                                                © 2026 Sentistock. All rights reserved.
                                            </p>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </body>
                </html>
                """.replace("{{RESET_URL}}", resetUrl);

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

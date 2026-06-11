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

        String resetButtonHtml = "";
        if (resetLink != null) {
            resetButtonHtml = """
                    <table border="0" cellpadding="0" cellspacing="0" style="margin: 32px auto;">
                        <tr>
                            <td align="center" style="border-radius: 8px; background-color: #fd6f22;">
                                <a href="{{RESET_LINK}}" target="_blank" style="display: inline-block; padding: 14px 32px; font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Arial, sans-serif; font-size: 15px; font-weight: 600; color: #ffffff; text-decoration: none; border-radius: 8px; border: 1px solid #fd6f22;">
                                    비밀번호 재설정
                                </a>
                            </td>
                        </tr>
                    </table>
                    """.replace("{{RESET_LINK}}", resetLink);
        }

        String htmlBody = """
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
                                            
                                            {{BUTTON}}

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
                """.replace("{{BUTTON}}", resetButtonHtml);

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
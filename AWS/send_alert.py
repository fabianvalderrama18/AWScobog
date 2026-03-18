#!/usr/bin/env python3

import smtplib
import sys
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from datetime import datetime

def send_alert(subject, message):
    """
    Envía alerta por email usando Gmail SMTP
    """
    sender_email = "fabianvalderrama18@gmail.com"
    app_password = "vrdzfyxmucxuoeu"
    recipient_email = "fabianvalderrama18@gmail.com"
    
    try:
        # Crear mensaje
        msg = MIMEMultipart()
        msg['From'] = sender_email
        msg['To'] = recipient_email
        msg['Subject'] = subject
        
        body = f"{message}\n\n--- Enviado desde AWS Monitor ---\nFecha: {datetime.now()}"
        msg.attach(MIMEText(body, 'plain'))
        
        # Conectar a Gmail SMTP
        print("Conectando a servidor SMTP de Gmail...")
        server = smtplib.SMTP('smtp.gmail.com', 587)
        server.starttls()
        
        print("Autenticando...")
        server.login(sender_email, app_password)
        
        print("Enviando email...")
        server.send_message(msg)
        server.quit()
        
        print("✅ Email enviado exitosamente!")
        return True
        
    except smtplib.SMTPAuthenticationError:
        print("❌ Error: El app password es incorrecto o Gmail lo rechazó")
        print("Solución: Verifica tu app password en https://myaccount.google.com/apppasswords")
        return False
    except smtplib.SMTPException as e:
        print(f"❌ Error SMTP: {e}")
        return False
    except Exception as e:
        print(f"❌ Error general: {e}")
        return False

if __name__ == "__main__":
    subject = "Test AWS Monitor - Python"
    message = "Este es un email de prueba desde Python para verificar la configuración de alertas."
    send_alert(subject, message)
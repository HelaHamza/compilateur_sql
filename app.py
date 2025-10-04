import sys
import subprocess
import os
from PyQt5.QtWidgets import (
    QApplication, QMainWindow, QWidget, QGridLayout, QLabel,
    QTextEdit, QPushButton, QFileDialog, QMessageBox
)
from PyQt5.QtGui import QFont
from PyQt5.QtCore import Qt, QThread, pyqtSignal

class CompilerThread(QThread):
    output_signal = pyqtSignal(str)
    error_signal = pyqtSignal(str)
    finished_signal = pyqtSignal()

    def __init__(self, query):
        super().__init__()
        self.query = query

    def run(self):
        cmd = "/home/hala-hamza/projet_compilation/result"

        if not os.path.isfile(cmd):
            self.error_signal.emit("Le compilateur SQL est introuvable.")
            self.finished_signal.emit()
            return

        try:
            with open("temp_query.sql", "w", encoding="utf-8") as temp_file:
                temp_file.write(self.query)

            process = subprocess.Popen(
                [cmd, "temp_query.sql"],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True
            )

            while True:
                output_line = process.stdout.readline()
                if output_line:
                    self.output_signal.emit(output_line.strip())
                error_line = process.stderr.readline()
                if error_line:
                    self.error_signal.emit(f"❌ Erreur du compilateur : {error_line.strip()}")

                if process.poll() is not None:
                    break

        except Exception as e:
            self.error_signal.emit(f"❌ Erreur inattendue : {str(e)}")
        finally:
            try:
                os.remove("temp_query.sql")
            except Exception as e:
                self.error_signal.emit(f"❌ Impossible de supprimer le fichier temporaire : {str(e)}")
            self.finished_signal.emit()

class SQLCompiler(QMainWindow):
    def __init__(self):
        super().__init__()

        self.setWindowTitle("Compilateur SQL")
        self.setGeometry(100, 100, 900, 600)
        self.setStyleSheet("background-color: #f4f4f4;")

        self.central_widget = QWidget(self)
        self.setCentralWidget(self.central_widget)
        layout = QGridLayout()

        title_font = QFont("Arial", 14, QFont.Bold)
        label_font = QFont("Arial", 12, QFont.Normal)
        text_font = QFont("Courier New", 11)

        title_label = QLabel("📝 Requête(s) SQL :")
        title_label.setFont(title_font)
        layout.addWidget(title_label, 0, 0)
        self.query_text = QTextEdit()
        self.query_text.setFont(text_font)
        self.query_text.setStyleSheet("background-color: #ffffff; color: #333333; border: 1px solid #cccccc; padding: 8px;")
        layout.addWidget(self.query_text, 1, 0, 1, 3)

        result_label = QLabel("📄 Résultat du compilateur :")
        result_label.setFont(title_font)
        layout.addWidget(result_label, 3, 0)
        self.result_text = QTextEdit()
        self.result_text.setFont(text_font)
        self.result_text.setReadOnly(True)
        self.result_text.setStyleSheet("background-color: #f0f0f0; color: #006400; border: 1px solid #cccccc; padding: 8px;")
        layout.addWidget(self.result_text, 4, 0, 1, 3)

        button_style = (
            "QPushButton { background-color: #007bff; color: #ffffff; border-radius: 5px; padding: 10px 20px; }"
            "QPushButton:hover { background-color: #0056b3; }"
            "QPushButton:pressed { background-color: #004080; }"
        )

        self.compile_button = QPushButton("Compiler 🛠️")
        self.compile_button.setStyleSheet(button_style)
        self.compile_button.clicked.connect(self.process_queries)
        layout.addWidget(self.compile_button, 2, 0)

        self.load_button = QPushButton("Charger un fichier 📂")
        self.load_button.setStyleSheet(button_style)
        self.load_button.clicked.connect(self.load_file)
        layout.addWidget(self.load_button, 2, 1)

       
        self.central_widget.setLayout(layout)

        self.compiler_threads = [] # Liste pour stocker les threads actifs

    def process_queries(self):
        all_queries = self.query_text.toPlainText().strip()
        if not all_queries:
            QMessageBox.warning(self, "Erreur", "Veuillez saisir au moins une requête SQL.")
            return

        queries = [q.strip() for q in all_queries.split(';') if q.strip()]

        if not queries:
            QMessageBox.warning(self, "Erreur", "Aucune requête SQL valide trouvée.")
            return

        self.result_text.clear()
        self.result_text.setStyleSheet("background-color: #f0f0f0; color: #333333;")
        self.compiler_threads = [] # Réinitialiser la liste des threads

        for i, query in enumerate(queries):
            self.result_text.append(f"⏳ Démarrage de l'exécution de la requête {i+1}...")
            compiler_thread = CompilerThread(query)
            compiler_thread.output_signal.connect(self.display_output)
            compiler_thread.error_signal.connect(self.display_error)
            compiler_thread.finished_signal.connect(self.thread_finished) # Connecter le signal de fin
            self.compiler_threads.append(compiler_thread)
            compiler_thread.start()

        self.compile_button.setEnabled(False) # Désactiver le bouton pendant le traitement
        self.result_text.append("...") # Indiquer que le traitement est en cours

    def display_output(self, output):
        self.result_text.setStyleSheet("background-color: #e6ffe6; color: #006400;")
        self.result_text.append(output)

    def display_error(self, error):
        self.result_text.setStyleSheet("background-color: #ffe6e6; color: #cc0000;")
        self.result_text.append(error)

    def thread_finished(self):
        # Vérifier si tous les threads sont terminés
        running_threads = [t for t in self.compiler_threads if t.isRunning()]
        if not running_threads:
            self.result_text.append("✅ Traitement de toutes les requêtes terminé.")
            self.compile_button.setEnabled(True) # Réactiver le bouton

    def load_file(self):
        file_name, _ = QFileDialog.getOpenFileName(
            self, "Ouvrir un fichier SQL", "", "Fichiers SQL (*.sql *.txt);;Tous les fichiers (*)"
        )
        if file_name:
            try:
                with open(file_name, "r", encoding="utf-8") as file:
                    content = file.read()
                    self.query_text.setText(content)
            except Exception as e:
                QMessageBox.critical(self, "Erreur de fichier", f"Impossible de lire le fichier : {str(e)}")

    def clear_text(self):
        self.query_text.clear()
        self.result_text.clear()

    def closeEvent(self, event):
        # S'assurer que tous les threads sont arrêtés proprement à la fermeture
        for thread in self.compiler_threads:
            if thread.isRunning():
                thread.quit()
                thread.wait()
        event.accept()

if __name__ == "__main__":
    app = QApplication(sys.argv)
    window = SQLCompiler()
    window.show()
    sys.exit(app.exec_())
"""File upload and management utilities"""
import os
from datetime import datetime
from werkzeug.utils import secure_filename


UPLOAD_FOLDER = 'static/uploads'
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif', 'bmp', 'webp'}
MAX_FILE_SIZE = 16 * 1024 * 1024  # 16MB


def allowed_file(filename):
    """Check if file has allowed extension"""
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS


def save_uploaded_file(file, prefix='file', subfolder=None):
    """Save an uploaded file and return its filename"""
    if not file or not file.filename:
        return None
    
    if not allowed_file(file.filename):
        raise ValueError(f"Tipo de archivo no permitido. Solo se permiten: {', '.join(ALLOWED_EXTENSIONS)}")
    
    filename = secure_filename(file.filename)
    timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
    filename = f"{prefix}_{timestamp}_{filename}"
    
    # Determinar carpeta de destino
    if subfolder:
        target_folder = os.path.join(UPLOAD_FOLDER, subfolder)
        os.makedirs(target_folder, exist_ok=True)
        filepath = os.path.join(target_folder, filename)
        return_path = f"{subfolder}/{filename}"
    else:
        os.makedirs(UPLOAD_FOLDER, exist_ok=True)
        filepath = os.path.join(UPLOAD_FOLDER, filename)
        return_path = filename
    
    file.save(filepath)
    return return_path  # Retornar ruta relativa desde uploads/


def delete_file(file_path):
    """Delete a file from the filesystem"""
    if not file_path:
        return
    
    # Si la ruta ya incluye 'uploads/', quitarla
    if file_path.startswith('uploads/'):
        file_path = file_path.replace('uploads/', '', 1)
    
    full_path = os.path.join(UPLOAD_FOLDER, file_path)
    if os.path.exists(full_path):
        try:
            os.remove(full_path)
        except OSError:
            pass  # Ignore errors when deleting files


def handle_image_upload(request, field_name, prefix, current_path=None):
    """Handle image upload for a specific field"""
    if field_name not in request.files:
        return current_path
    
    file = request.files[field_name]
    
    # If no file selected, keep current
    if not file.filename:
        return current_path
    
    # Delete old file if exists
    if current_path:
        delete_file(current_path)
    
    # Save new file and return with uploads/ prefix for database
    filename = save_uploaded_file(file, prefix)
    return f"uploads/{filename}" if filename else current_path


def handle_multiple_images(request, field_name, prefix):
    """
    Handle multiple image uploads for a specific field
    
    Args:
        request: Flask request object
        field_name: Name of the file input field
        prefix: Prefix for the filename (e.g., 'evidencia', 'levantamiento')
        
    Returns:
        List of file paths with 'uploads/' prefix
    """
    if field_name not in request.files:
        return []
    
    files = request.files.getlist(field_name)
    saved_paths = []
    
    for file in files:
        if file and file.filename:
            try:
                filename = save_uploaded_file(file, prefix)
                if filename:
                    saved_paths.append(f"uploads/{filename}")
            except ValueError as e:
                # Skip invalid files but continue with others
                print(f"Error saving file {file.filename}: {str(e)}")
                continue
    
    return saved_paths


def save_file_to_temp(file, prefix='file'):
    """
    Save a file to the temp subfolder
    
    Args:
        file: FileStorage object from Flask request
        prefix: Prefix for the filename
        
    Returns:
        Full path with 'uploads/temp/' prefix for database
    """
    if not file or not file.filename:
        return None
    
    filename = save_uploaded_file(file, prefix, subfolder='temp')
    return f"uploads/{filename}" if filename else None

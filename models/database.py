"""Database connection and operations"""
import mysql.connector
from contextlib import contextmanager
from config import DB_CONFIG


@contextmanager
def get_db_connection():
    """Context manager for database connections"""
    config = DB_CONFIG.copy()
    config['connect_timeout'] = 10
    config['autocommit'] = False
    
    conn = None
    try:
        try:
            config['pool_name'] = 'mypool'
            config['pool_size'] = 5
            config['pool_reset_session'] = True
            conn = mysql.connector.connect(**config)
        except mysql.connector.Error:
            # Fallback without pool
            config_simple = DB_CONFIG.copy()
            config_simple['connect_timeout'] = 10
            conn = mysql.connector.connect(**config_simple)
        
        yield conn
        conn.commit()
    except Exception:
        if conn:
            conn.rollback()
        raise
    finally:
        if conn:
            conn.close()


def execute_query(query, params=None, fetch_one=False, fetch_all=False):
    """Execute a query and return results"""
    with get_db_connection() as conn:
        cursor = conn.cursor(dictionary=True)
        cursor.execute(query, params or ())
        
        if fetch_one:
            result = cursor.fetchone()
        elif fetch_all:
            result = cursor.fetchall()
        else:
            result = cursor.lastrowid
        
        cursor.close()
        return result

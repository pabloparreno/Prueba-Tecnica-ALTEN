from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.dummy import DummyOperator
from airflow.models import BaseOperator

# Argumentos default pedidos en el ejercicio

default_args = {
    'owner': 'airflow',
    'depends_on_past': False,
    'start_date': datetime(1900, 1, 1),
    'retries': 1,
    'retry_delay': timedelta(seconds=5)
}


# Operador custom TimeDiff

class TimeDiff(BaseOperator):
    def __init__(self, diff_date, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.diff_date = diff_date

    def execute(self, context):
        now = datetime.utcnow()
        diff = now - self.diff_date

        self.log.info(f"Diferencia con la fecha actual: {diff}")
        return diff


# Definimos el DAG

with DAG(
    dag_id='test',
    default_args=default_args,
    schedule_interval='0 3 * * *',  # 03:00 UTC daily
    catchup=False
) as dag:

    # Tareas Start y end 
    start = DummyOperator(task_id='start')
    end = DummyOperator(task_id='end')

    # Generamos las tareas dinámicamente
    
    N = 6  # Podemos cambiar el numero de tareas

    tasks = []

    for i in range(1, N + 1):
        task = DummyOperator(task_id=f'task_{i}')
        tasks.append(task)

    # La tarea start precede al resto
    start >> tasks

    # Tareas impares dependen de las pares
    odd_tasks = [t for idx, t in enumerate(tasks, start=1) if idx % 2 != 0]
    even_tasks = [t for idx, t in enumerate(tasks, start=1) if idx % 2 == 0]

    for even_task in even_tasks:
        for odd_task in odd_tasks:
            odd_task >> even_task

    # Todas las tareas van antes que la tarea end

    tasks >> end

   
    # TimeDiff task
  
    time_diff_task = TimeDiff(
        task_id='time_diff_task',
        diff_date=datetime(2020, 1, 1)
    )

    start >> time_diff_task >> end

    """¿Qué es un Hook? ¿En qué se diferencia de una conexión? Puedes responder en un comentario dentro del código. """

    #Llamamos conexión a los parámetros necesarios para conectarse a un sistema. El hook es un encapsulado que engloba la conexión y las querys u operaciones que queremos realizar sobre el sistema
    # Conexion = datos/configuración de acceso
    # Hook = herramienta/clase que usa esa configuración para trabajar con el sistema 
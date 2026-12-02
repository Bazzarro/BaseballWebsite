

pip install -r requirements.txt
python db_setup.py  
pip install -r frontend/requirements.txt
cd frontend/src
python app.py
echo open http://localhost:8050 to see the dasboard!
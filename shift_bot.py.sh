pip install python-telegram-bot --upgrade

8863374393:AAFZKQbiXiS0fE_bZhwQbNmbGkjP_fQm58U


import logging
from datetime import datetime, timedelta
from telegram import Update
from telegram.ext import Application, CommandHandler, ContextTypes

# --- НАСТРОЙКИ ---
TOKEN = '8863374393:AAFZKQbiXiS0fE_bZhwQbNmbGkjP_fQm58U'
logging.basicConfig(format='%(asctime)s - %(name)s - %(levelname)s - %(message)s', level=logging.INFO)

# --- ДАННЫЕ ГРАФИКА ---
# Задаем ДАТУ НАЧАЛА ПЕРВОЙ СМЕНЫ (цифра "3" в вашем графике)
# ВАЖНО: Укажите здесь правильную дату и время начала вашей смены
START_DATE = datetime(2024, 1, 1, 8, 0, 0)

# Создаем массив с типами смен в том порядке, как они идут в вашем 10-дневном цикле
SHIFT_CYCLE = ["Ночь", "День", "Ночь", "День", "Ночь", "День", "Ночь", "День", "Ночь", "День"] # Проверьте это!

# --- ЛОГИКА ОПРЕДЕЛЕНИЯ СМЕНЫ ---
async def get_current_shift():
    now = datetime.now()
    # Вычисляем, сколько времени прошло с начала первой смены
    time_delta = now - START_DATE
    # Получаем номер текущей смены (целое количество прошедших 12-часовых интервалов)
    shift_number = int(time_delta.total_seconds() // (12 * 3600))
    
    # Вычисляем позицию в 10-дневном цикле (0-9) и получаем тип смены
    shift_index = shift_number % len(SHIFT_CYCLE)
    current_shift_type = SHIFT_CYCLE[shift_index]
    
    # Вычисляем, сколько времени осталось до конца смены
    shift_start = START_DATE + timedelta(hours=12 * shift_number)
    shift_end = shift_start + timedelta(hours=12)
    time_left = shift_end - now
    hours_left = int(time_left.total_seconds() // 3600)
    minutes_left = int((time_left.total_seconds() % 3600) // 60)
    
    return current_shift_type, hours_left, minutes_left

# --- ОБРАБОТЧИКИ КОМАНД БОТА ---
async def start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    await update.message.reply_text("Привет! Я бот-график. Отправь /shift, чтобы узнать текущую смену.")

async def shift(update: Update, context: ContextTypes.DEFAULT_TYPE):
    shift_type, hours, minutes = await get_current_shift()
    await update.message.reply_text(f"Текущая смена: {shift_type}\nДо конца смены осталось: {hours} ч. {minutes} мин.")

# --- ЗАПУСК БОТА ---
def main():
    app = Application.builder().token(TOKEN).build()
    app.add_handler(CommandHandler("start", start))
    app.add_handler(CommandHandler("shift", shift))
    app.run_polling()

if __name__ == '__main__':
    main()
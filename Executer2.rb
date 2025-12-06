class RetryExecutor
  def initialize(max_attempts: 3, delay: 1)
    # 1. ЗАХИСТ: Перевіряємо, щоб не ввели дурницю
    if max_attempts < 1
      raise ArgumentError, "Кількість спроб має бути мінімум 1"
    end
    
    @max_attempts = max_attempts
    @delay = delay
  end

  def run
    # 2. ЗАХИСТ: Перевіряємо, чи передали нам код
    unless block_given?
      raise ArgumentError, "Метод run потребує блоку (do ... end)"
    end

    attempts = 0

    begin
      attempts += 1
      # Результат виконання блоку повертаємо назовні
      return yield 
    rescue StandardError => e
      # Ловимо помилку, але не реагуємо на Ctrl+C (Interrupt)
      
      # 3. ЛОГІКА: Повідомлення про помилку
      puts "[RetryExecutor] Спроба #{attempts} невдала: #{e.message}"

      if attempts < @max_attempts
        puts "[RetryExecutor] Чекаємо #{@delay} сек..."
        sleep @delay
        retry
      else
        puts "[RetryExecutor] Всі спроби вичерпано."
        raise e
      end
    end
  end
end

# --- ДЕМОНСТРАЦІЯ ---

puts "--- ТЕСТ 1: Успіх з другої спроби ---"
executor = RetryExecutor.new(max_attempts: 3, delay: 0.5)
counter = 0

# Отримуємо результат у змінну result
result = executor.run do
  counter += 1
  puts "  -> Виклик №#{counter}..."
  
  # Падаємо тільки перші 2 рази 
  raise "Збій мережі" if counter < 2
  
  "Секретні дані" # Це повернеться у змінну result
end

puts "Результат: #{result}"


puts "\n--- ТЕСТ 2: Повна невдача ---"
fail_executor = RetryExecutor.new(max_attempts: 2, delay: 0.2)

begin
  fail_executor.run do
    puts "  -> Спроба підключення..."
    raise "Критична помилка сервера 500"
  end
rescue StandardError => e
  puts "Програму перехоплено на рівні main: #{e.message}"
end
global _start

section .data
    filename db "output.txt", 0    ; имя файла
    message db "Hello, world!", 10 ; строка для записи
    message_len equ $ - message    ; длина строки
    
    success_msg db "File written successfully!", 10
    success_len equ $ - success_msg
    
    error_open_msg db "Error: Failed to open file!", 10
    error_open_len equ $ - error_open_msg
    
    error_write_msg db "Error: Failed to write to file!", 10
    error_write_len equ $ - error_write_msg
    
    error_close_msg db "Error: Failed to close file!", 10
    error_close_len equ $ - error_close_msg

section .text
_start:
    ; === ОТКРЫТИЕ ФАЙЛА ===
    mov rax, 2                     ; системный вызов open
    mov rdi, filename              ; имя файла
    mov rsi, 0x241                 ; флаги: O_WRONLY|O_CREAT|O_TRUNC
    mov rdx, 0644o                 ; права доступа: rw-r--r--
    syscall

    ; === ПРОВЕРКА УСПЕШНОСТИ ОТКРЫТИЯ ===
    cmp rax, 0                     ; проверяем возвращаемое значение
    jl open_error                  ; если отрицательное - ошибка открытия

    ; Сохраняем файловый дескриптор
    mov r8, rax

    ; === ЗАПИСЬ В ФАЙЛ ===
    mov rax, 1                     ; системный вызов write
    mov rdi, r8                    ; файловый дескриптор
    mov rsi, message               ; данные для записи
    mov rdx, message_len           ; длина данных
    syscall

    ; === ПРОВЕРКА УСПЕШНОСТИ ЗАПИСИ ===
    cmp rax, 0                     ; проверяем возвращаемое значение
    jl write_error                 ; если отрицательное - ошибка записи
    cmp rax, message_len           ; проверяем количество записанных байтов
    jne write_error                ; если записалось не всё - ошибка

    ; === ЗАКРЫТИЕ ФАЙЛА ===
    mov rax, 3                     ; системный вызов close
    mov rdi, r8                    ; файловый дескриптор
    syscall

    ; === ПРОВЕРКА УСПЕШНОСТИ ЗАКРЫТИЯ ===
    cmp rax, 0                     ; проверяем возвращаемое значение
    jl close_error                 ; если отрицательное - ошибка закрытия

    ; === СООБЩЕНИЕ ОБ УСПЕХЕ ===
    mov rax, 1                     ; write
    mov rdi, 1                     ; stdout
    mov rsi, success_msg
    mov rdx, success_len
    syscall

    ; === УСПЕШНОЕ ЗАВЕРШЕНИЕ ===
    mov rax, 60                    ; exit
    mov rdi, 0                     ; код возврата 0
    syscall

; === ОБРАБОТЧИКИ ОШИБОК ===

write_error:
    ; Ошибка записи - файл открыт, нужно закрыть!
    mov rax, 3                     ; close
    mov rdi, r8
    syscall
    ; Проверка закрытия не обязательна, так как уже обрабатываем ошибку

open_error:
    ; Ошибка открытия - файл не открыт, закрывать не нужно!
    mov rax, 1                     ; write
    mov rdi, 2                     ; stderr
    mov rsi, error_open_msg
    mov rdx, error_open_len
    syscall
    
    mov rax, 60                    ; exit
    mov rdi, 1                     ; код возврата 1
    syscall

close_error:
    ; Ошибка закрытия - файл был открыт, но закрыть не удалось
    mov rax, 1                     ; write
    mov rdi, 2                     ; stderr
    mov rsi, error_close_msg
    mov rdx, error_close_len
    syscall
    
    mov rax, 60                    ; exit
    mov rdi, 1                     ; код возврата 1
    syscall

package service

import (
	"bytes"
	"context"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"time"
)

type CodeExecutionService struct {
	TimeoutSeconds int
}

func NewCodeExecutionService(timeoutSeconds int) *CodeExecutionService {
	return &CodeExecutionService{TimeoutSeconds: timeoutSeconds}
}

type RunResult struct {
	Stdout   string `json:"stdout"`
	Stderr   string `json:"stderr"`
	ExitCode int    `json:"exit_code"`
	TimedOut bool   `json:"timed_out"`
	Error    string `json:"error,omitempty"`
}

// RunGoCode выполняет переданный Go-код в временной директории с таймаутом.
// Это упрощённая песочница (для учебного проекта). В продакшене лучше использовать Docker.
func (s *CodeExecutionService) RunGoCode(ctx context.Context, code string) (*RunResult, error) {
	// Создаём временную директорию
	tmpDir, err := os.MkdirTemp("", "go-run-*")
	if err != nil {
		return nil, fmt.Errorf("create temp dir: %w", err)
	}
	defer os.RemoveAll(tmpDir)

	// Записываем код в main.go
	mainFile := filepath.Join(tmpDir, "main.go")
	if err := os.WriteFile(mainFile, []byte(code), 0644); err != nil {
		return nil, fmt.Errorf("write code: %w", err)
	}

	// Создаём контекст с таймаутом
	timeout := time.Duration(s.TimeoutSeconds) * time.Second
	runCtx, cancel := context.WithTimeout(ctx, timeout)
	defer cancel()

	// Запускаем go run
	cmd := exec.CommandContext(runCtx, "go", "run", mainFile)
	cmd.Dir = tmpDir

	var stdout, stderr bytes.Buffer
	cmd.Stdout = &stdout
	cmd.Stderr = &stderr

	err = cmd.Run()

	result := &RunResult{
		Stdout: stdout.String(),
		Stderr: stderr.String(),
	}

	if runCtx.Err() == context.DeadlineExceeded {
		result.TimedOut = true
		result.ExitCode = -1
		result.Error = "execution timed out"
		return result, nil
	}

	if err != nil {
		if exitErr, ok := err.(*exec.ExitError); ok {
			result.ExitCode = exitErr.ExitCode()
		} else {
			result.ExitCode = 1
			result.Error = err.Error()
		}
	} else {
		result.ExitCode = 0
	}

	return result, nil
}

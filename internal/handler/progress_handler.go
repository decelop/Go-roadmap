package handler

import (
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"go-roadmap-platform/internal/middleware"
	"go-roadmap-platform/internal/service"
)

type ProgressHandler struct {
	progress *service.ProgressService
}

func NewProgressHandler(progress *service.ProgressService) *ProgressHandler {
	return &ProgressHandler{progress: progress}
}

func (h *ProgressHandler) CompleteTopic(c *gin.Context) {
	userID, ok := middleware.GetUserID(c)
	if !ok {
		Unauthorized(c, "unauthorized")
		return
	}

	topicID, err := uuid.Parse(c.Param("id"))
	if err != nil {
		BadRequest(c, "invalid topic id")
		return
	}

	if err := h.progress.CompleteTopic(c.Request.Context(), userID, topicID); err != nil {
		InternalError(c, err.Error())
		return
	}
	JSON(c, http.StatusOK, gin.H{"status": "ok"})
}

type completeTaskRequest struct {
	Code *string `json:"code"`
}

func (h *ProgressHandler) CompleteTask(c *gin.Context) {
	userID, ok := middleware.GetUserID(c)
	if !ok {
		Unauthorized(c, "unauthorized")
		return
	}

	taskID, err := uuid.Parse(c.Param("id"))
	if err != nil {
		BadRequest(c, "invalid task id")
		return
	}

	var req completeTaskRequest
	_ = c.ShouldBindJSON(&req)

	if err := h.progress.CompleteTask(c.Request.Context(), userID, taskID, req.Code); err != nil {
		InternalError(c, err.Error())
		return
	}
	JSON(c, http.StatusOK, gin.H{"status": "ok"})
}

func (h *ProgressHandler) Summary(c *gin.Context) {
	userID, ok := middleware.GetUserID(c)
	if !ok {
		Unauthorized(c, "unauthorized")
		return
	}

	summary, err := h.progress.GetSummary(c.Request.Context(), userID)
	if err != nil {
		InternalError(c, err.Error())
		return
	}
	JSON(c, http.StatusOK, summary)
}

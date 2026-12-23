package handler

import (
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"go-roadmap-platform/internal/middleware"
	"go-roadmap-platform/internal/service"
)

type RoadmapHandler struct {
	roadmap *service.RoadmapService
}

func NewRoadmapHandler(roadmap *service.RoadmapService) *RoadmapHandler {
	return &RoadmapHandler{roadmap: roadmap}
}

func (h *RoadmapHandler) GetRoadmap(c *gin.Context) {
	var userID *uuid.UUID
	if id, ok := middleware.GetUserID(c); ok {
		userID = &id
	}

	parts, err := h.roadmap.GetFullRoadmap(c.Request.Context(), userID)
	if err != nil {
		InternalError(c, err.Error())
		return
	}
	JSON(c, http.StatusOK, gin.H{"parts": parts})
}

func (h *RoadmapHandler) GetTopic(c *gin.Context) {
	id, err := uuid.Parse(c.Param("id"))
	if err != nil {
		BadRequest(c, "invalid topic id")
		return
	}

	var userID *uuid.UUID
	if uid, ok := middleware.GetUserID(c); ok {
		userID = &uid
	}

	topic, err := h.roadmap.GetTopic(c.Request.Context(), id, userID)
	if err != nil {
		InternalError(c, err.Error())
		return
	}
	JSON(c, http.StatusOK, topic)
}

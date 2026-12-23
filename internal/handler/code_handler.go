package handler

import (
	"net/http"

	"github.com/gin-gonic/gin"
	"go-roadmap-platform/internal/service"
)

type CodeHandler struct {
	codeService *service.CodeExecutionService
}

func NewCodeHandler(codeService *service.CodeExecutionService) *CodeHandler {
	return &CodeHandler{codeService: codeService}
}

type runCodeRequest struct {
	Code string `json:"code" binding:"required"`
}

func (h *CodeHandler) Run(c *gin.Context) {
	var req runCodeRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		BadRequest(c, "code is required")
		return
	}

	if len(req.Code) > 50000 {
		BadRequest(c, "code is too long")
		return
	}

	result, err := h.codeService.RunGoCode(c.Request.Context(), req.Code)
	if err != nil {
		InternalError(c, err.Error())
		return
	}

	JSON(c, http.StatusOK, result)
}


const express = require('express');
const Task = require('../models/Task');
const authMiddleware = require('../middleware/authMiddleware');

const router = express.Router();

// All routes below require login
router.use(authMiddleware);

// CREATE TASK
router.post('/', async (req, res) => {
  try {
    const { title, description, priority, dueDateTime } = req.body;

    if (!title || !dueDateTime) {
      return res.status(400).json({
        message: 'Title and due date are required'
      });
    }

    const task = await Task.create({
      userId: req.user.id,
      title,
      description,
      priority,
      dueDateTime
    });

    res.status(201).json({
      message: 'Task created successfully',
      task
    });

  } catch (error) {
    res.status(500).json({
      message: 'Failed to create task',
      error: error.message
    });
  }
});

// GET ALL TASKS OF LOGGED-IN USER
router.get('/', async (req, res) => {
  try {
    const tasks = await Task.find({
      userId: req.user.id
    }).sort({ createdAt: -1 });

    res.json({
      message: 'Tasks fetched successfully',
      tasks
    });

  } catch (error) {
    res.status(500).json({
      message: 'Failed to fetch tasks',
      error: error.message
    });
  }
});

// UPDATE TASK
router.put('/:id', async (req, res) => {
  try {
    const allowedFields = [
      'title',
      'description',
      'priority',
      'dueDateTime',
      'completed'
    ];

    const updates = {};

    for (const field of allowedFields) {
      if (req.body[field] !== undefined) {
        updates[field] = req.body[field];
      }
    }

    if (updates.title !== undefined && !updates.title.trim()) {
      return res.status(400).json({
        message: 'Title cannot be empty'
      });
    }

    const task = await Task.findOneAndUpdate(
      {
        _id: req.params.id,
        userId: req.user.id
      },
      updates,
      {
        new: true,
        runValidators: true
      }
    );

    if (!task) {
      return res.status(404).json({
        message: 'Task not found'
      });
    }

    res.json({
      message: 'Task updated successfully',
      task
    });

  } catch (error) {
    res.status(400).json({
      message: 'Failed to update task',
      error: error.message
    });
  }
});

// DELETE TASK
router.delete('/:id', async (req, res) => {
  try {
    const task = await Task.findOneAndDelete({
      _id: req.params.id,
      userId: req.user.id
    });

    if (!task) {
      return res.status(404).json({
        message: 'Task not found'
      });
    }

    res.json({
      message: 'Task deleted successfully'
    });

  } catch (error) {
    res.status(400).json({
      message: 'Failed to delete task',
      error: error.message
    });
  }
});

module.exports = router;

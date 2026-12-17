/* ==========================================================================
   data.js — Single place to manage all ITC-C506 schoolwork entries.

   HOW TO ADD A NEW SUBMISSION LATER:
   Find the matching term (prelim, midterm, or finals) and category
   (assignments, "performance-tasks", quizzes, or exam) below, then paste
   an object inside its array like this:

     {
       title: "Exercise #WW-P1: Creating ePortfolio",
       date: "2026-12-17",
       status: "Completed",
       summary: "Designed and deployed the ITC-C506 ePortfolio with two articles.",
       link: "https://example.com/my-submission" // optional
     }
   ========================================================================== */

window.PORTFOLIO_DATA = {
  terms: {
    prelim: {
      label: "Prelim Term",
      page: "prelim.html"
    },
    midterm: {
      label: "Midterm",
      page: "midterm.html"
    },
    finals: {
      label: "Final Term",
      page: "finals.html"
    }
  },

  categories: {
    assignments: {
      label: "Assignments",
      description: "Written exercises, problem sets, and take-home coursework for this term."
    },
    "performance-tasks": {
      label: "Performance Tasks",
      description: "Hands-on labs, predictive models, and applied projects for this term."
    },
    quizzes: {
      label: "Quizzes",
      description: "Short assessments, concept checks, and weekly evaluations for this term."
    },
    exam: {
      label: "Exam",
      description: "Major period examination outputs and reflections for this term."
    }
  },

  /* All 12 schoolwork buckets start empty until you are ready to post entries */
  items: {
    prelim: {
      assignments: [],
      "performance-tasks": [],
      quizzes: [],
      exam: []
    },
    midterm: {
      assignments: [],
      "performance-tasks": [],
      quizzes: [],
      exam: []
    },
    finals: {
      assignments: [],
      "performance-tasks": [],
      quizzes: [],
      exam: []
    }
  }
};

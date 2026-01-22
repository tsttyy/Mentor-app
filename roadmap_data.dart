// lib/data/roadmap_data.dart
// Centralized roadmap data for all levels, branches, and subjects.

final Map<String, dynamic> roadmapData = {
  "School": {
    "Classes": {
      "1st to 5th": ["Maths", "English", "EVS", "General Knowledge"],
      "6th to 8th": [
        "Maths",
        "Science",
        "English",
        "Social Studies",
        "Computer",
      ],
      "9th to 10th": [
        "Mathematics",
        "Physics",
        "Chemistry",
        "Biology",
        "English",
        "Social Studies",
        "Hindi",
      ],
    },
  },

  "College": {
    "Intermediate": {
      "MPC": ["Maths", "Physics", "Chemistry", "English", "Computer Science"],
      "BiPC": ["Botany", "Zoology", "Chemistry", "Physics", "English"],
      "CEC": ["Commerce", "Economics", "Civics", "English", "Business Studies"],
      "HEC": ["History", "Economics", "Civics", "English"],
    },
    "Diploma": {
      "CSE": ["Programming", "Networking", "Database Systems", "Electronics"],
      "ECE": ["Circuits", "Signals", "Digital Electronics", "Embedded Systems"],
      "Mechanical": [
        "Thermodynamics",
        "Fluid Mechanics",
        "Engineering Drawing",
        "Manufacturing Process",
      ],
      "Civil": [
        "Surveying",
        "Structural Engineering",
        "Geotechnical",
        "Drawing",
      ],
    },
    "UG": {
      "B.Tech": {
        "CSE": [
          "Programming in C",
          "Data Structures",
          "DBMS",
          "Operating Systems",
          "Machine Learning",
          "AI Fundamentals",
        ],
        "ECE": [
          "Digital Circuits",
          "Microprocessors",
          "Signals & Systems",
          "Communication Systems",
        ],
        "EEE": [
          "Electrical Circuits",
          "Power Systems",
          "Control Systems",
          "Machines",
        ],
        "Mechanical": [
          "Design of Machines",
          "Thermal Engineering",
          "Kinematics",
          "Manufacturing",
        ],
        "Civil": [
          "Surveying",
          "Construction Technology",
          "Structural Analysis",
          "Transportation",
        ],
      },
      "Degree": {
        "B.Sc": [
          "Physics",
          "Chemistry",
          "Mathematics",
          "Computer Applications",
          "Statistics",
        ],
        "B.Com": [
          "Financial Accounting",
          "Economics",
          "Business Law",
          "Taxation",
        ],
        "BA": ["History", "Political Science", "Sociology", "English"],
      },
    },
    "PG": {
      "M.Tech": {
        "CSE": [
          "Advanced Algorithms",
          "Deep Learning",
          "Cloud Computing",
          "AI Research",
        ],
        "ECE": ["VLSI Design", "Embedded Systems", "Signal Processing"],
        "Civil": ["Structural Design", "Hydrology", "Construction Management"],
      },
      "MBA": [
        "Marketing Management",
        "Financial Analysis",
        "Human Resource",
        "Strategic Management",
      ],
      "M.Sc": [
        "Advanced Physics",
        "Organic Chemistry",
        "Data Science",
        "Mathematics",
      ],
    },
  },

  "Professional": {
    "Courses": {
      "Data Science": [
        "Python",
        "Statistics",
        "Machine Learning",
        "Power BI",
        "Data Visualization",
      ],
      "Cyber Security": [
        "Networking",
        "Ethical Hacking",
        "Cryptography",
        "Risk Management",
      ],
      "AI & ML": [
        "Deep Learning",
        "Computer Vision",
        "NLP",
        "Reinforcement Learning",
      ],
      "Web Development": [
        "HTML",
        "CSS",
        "JavaScript",
        "React",
        "Node.js",
        "Firebase",
      ],
      "Flutter Development": [
        "Dart Programming",
        "State Management",
        "Firebase Integration",
        "App Deployment",
      ],
    },
  },
};
